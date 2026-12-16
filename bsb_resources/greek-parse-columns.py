#!/usr/bin/env python3
"""
Read a TSV file, take the parsing code and split each value into
its own columns (part of speech, case, gender, number, person, aspect, mood,
voice and degree).
Saves the result as a new TSV file.

Usage:
    python greek-parse-columns.py input.tsv -o output.tsv
    python greek-parse-columns.py input.tsv --no-header
"""

import argparse
import csv
import re
import sys
from collections import Counter

# Column to parse (can be changed to a different column name or index)
parse_column = "Parsing"

# The new columns, in the order they are added to the output
NEW_COLUMNS = ["Part of Speech", "Case", "Gender", "Number", "Person",
               "Aspect", "Mood", "Voice", "Degree"]

# The first segment of a code (before the first "-") gives the part of speech
POS_MAP = {
    # Helper Family (Uninflected) Parts of Speech
    "Adv": "Adverb",
    "Conj": "Conjunction",
    "Prtcl": "Particle",
    "Prep": "Preposition",
    "I": "Interjection",
    "IntPrtcl": "Interrogative Particle",
    
    # Noun Family (Case, Gender, Number) Parts of Speech
    "Art": "Article",
    "Adj": "Adjective",
    "DPro": "Demonstrative Pronoun",
    "IPro": "Interrogative/Indefinite Pronoun",
    "N": "Noun",
    "RecPro": "Reciprocal Pronoun",
    "RelPro": "Relative Pronoun",
    
    # Noun Family B (Case, Gender, Number, Person) Parts of Speech
    "PPro": "Personal Pronoun",
    "RefPro": "Reflexive Pronoun",

    # Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
        # Infinite Verb Family (Aspect, Voice) Parts of Speech
        # Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
    "V": "Verb",
    # Miscellaneous Parts of Speech    
    "Heb": "Hebrew Word",
    "Aram": "Aramaic Word",
    "Indec": "Indeclinable",
}

ASPECT = {"P": "Present", "I": "Imperfect", "F": "Future",
          "A": "Aorist", "R": "Perfect", "L": "Pluperfect"}
MOODS = {"I": "Indicative", "M": "Imperative", "S": "Subjunctive",
         "O": "Optative", "N": "Infinitive", "P": "Participle"}
VOICES = {"A": "Active", "M": "Middle", "P": "Passive", "M/P": "Middle or Passive"}
CASES = {"N": "Nominative", "G": "Genitive", "D": "Dative",
         "A": "Accusative", "V": "Vocative"}
GENDERS = {"M": "Masculine", "F": "Feminine", "N": "Neuter"}
PERSONS = {"1": "1st", "2": "2nd", "3": "3rd"}
NUMBERS = {"S": "Singular", "P": "Plural"}
DEGREES = {"C": "Comparative", "S": "Superlative"}

# Aspect + mood + voice, e.g. "AIA", "PPM/P", "PI" (no voice), "M" (mood only)
VERB_FORM = re.compile(r"([PIFARL])?([IMSONP])(M/P|[AMP])?")

# Case, gender, person, number. Gender and person are not always present,
# e.g. "NMS", "A1P", "GF3S", "3S"
INFLECTION = re.compile(r"([NGDAV])?([MFN])?([123])?([SP])")

# Find the index of the column to split, either by name or by number
def resolve_column(header, column, has_header):
    """Return the zero-based index of the column (by name or number)."""
    if has_header and column in header:
        return header.index(column)
    try:
        idx = int(column)
    except ValueError:
        sys.exit(f"Column '{column}' not found. Available: {header}")
    if not 0 <= idx < len(header):
        sys.exit(f"Column index {idx} out of range (0-{len(header) - 1}).")
    return idx

# Split one morphology code into all of its elements
def parse_code(code):
    """Return a dict of {column name: value}, or None if the code is not recognised.

    Elements that do not apply to a word are left as empty strings.

    Examples:
        N-NFS      noun, nominative feminine singular
        V-AIA-3S   verb, aorist indicative active, 3rd singular
        V-PPM/P-GMP  verb, present participle middle/passive, genitive masculine plural
        Adj-NMS-C  adjective, nominative masculine singular, comparative
    """
    result = dict.fromkeys(NEW_COLUMNS, "")
    code = code.strip()
    if not code:
        return result

    pos, *parts = code.split("-")
    if pos not in POS_MAP:
        return None
    result["Part of Speech"] = POS_MAP[pos]

    # Verbs have an extra segment for aspect, mood and voice
    if pos == "V":
        match = VERB_FORM.fullmatch(parts.pop(0)) if parts else None
        if not match:
            return None
        aspect, mood, voice = match.groups()
        result["Aspect"] = ASPECT.get(aspect, "")
        result["Mood"] = MOODS[mood]
        result["Voice"] = VOICES.get(voice, "")

    # Adjectives and adverbs can end with a degree: -C or -S
    if pos in ("Adj", "Adv") and parts and parts[-1] in DEGREES:
        result["Degree"] = DEGREES[parts.pop()]

    # Whatever is left is the case / gender / person / number segment
    if parts:
        match = INFLECTION.fullmatch(parts.pop(0))
        if not match or parts:
            return None
        case, gender, person, number = match.groups()
        result["Case"] = CASES.get(case, "")
        result["Gender"] = GENDERS.get(gender, "")
        result["Person"] = PERSONS.get(person, "")
        result["Number"] = NUMBERS[number]

    return result

# Main function to parse arguments, read input TSV, process data, and write output TSV
def main():
    # Parse command-line arguments
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("input", help="Path to input TSV file")
    parser.add_argument("-o", "--output", help="Output path (default: <input>_new.tsv)")
    parser.add_argument("--no-header", action="store_true",
                        help="Input file has no header row")
    parser.add_argument("-c", "--column", default=parse_column,
                        help="Name or zero-based index of the column holding "
                             "the codes (default: %(default)s)")
    args = parser.parse_args()

    # Determine output file path
    output = args.output or args.input.rsplit(".", 1)[0] + "_new.tsv"
    
    # Determine if the input file has a header row
    has_header = not args.no_header
    
    # Read the input TSV file into a list of rows, where each row is a list of strings
    # QUOTE_NONE keeps quote characters in your data untouched
    with open(args.input, newline="", encoding="utf-8") as f:
        rows = list(csv.reader(f, delimiter="\t", quoting=csv.QUOTE_NONE))

    # Check if the input file is empty and exit with an error message if it is
    if not rows:
        sys.exit("Input file is empty.")

    # Determine the header and data rows based on whether the input has a header
    header = rows[0] if has_header else [str(i) for i in range(len(rows[0]))]
    data = rows[1:] if has_header else rows
    
    # Resolve the index of the column to parse based on the header and column name 
    col_idx = resolve_column(header, args.column, has_header)
    
    # Process each row, splitting its code into the new columns
    new_cols = []
    unknown = Counter()  # codes that could not be parsed, with how often each occurs
    for line_number, row in enumerate(data, start=2 if has_header else 1):
        try:
            value = row[col_idx]
        except IndexError:
            print(f"Warning: line {line_number} has no column {col_idx}. Using empty string.",
                  file=sys.stderr)
            value = ""

        parsed = parse_code(value)
        if parsed is None:
            unknown[value] += 1
            parsed = dict.fromkeys(NEW_COLUMNS, "")
            parsed["Part of Speech"] = "UNKNOWN"
        new_cols.append([parsed[name] for name in NEW_COLUMNS])

    # Write the output TSV with the new columns added to each row
    with open(output, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, delimiter="\t", quoting=csv.QUOTE_NONE,
                            quotechar=None, lineterminator="\n")

        # Write header row with new column names if input has a header
        if has_header:
            writer.writerow(header + NEW_COLUMNS)

        # Write each row with its new columns
        for row, new in zip(data, new_cols):
            writer.writerow(row + new)

    print(f"Wrote {len(data)} rows with {len(NEW_COLUMNS)} new columns to {output}")
    for code, count in unknown.most_common():
        print(f"Warning: unrecognised code {code!r} on {count} row(s)", file=sys.stderr)

# Run the main function if this script is executed directly
if __name__ == "__main__":
    main()