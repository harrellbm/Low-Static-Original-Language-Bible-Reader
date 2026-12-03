#!/usr/bin/env python3
"""
Read a TSV file, take the parsing code and split each value into
its own columns based on the parse structure.
Saves the result as a new TSV file.

Usage:
    python greek-parse-columns.py input.tsv -o output.tsv
    python greek-parse-columns.py input.tsv --no-header
"""

import argparse
import csv
import sys

# Column to parse (can be changed to a different column name or index)
parse_column = "Parsing"

# Map of leading parse characters to part of speech
POS_MAP = {
    "V": "Verb",
    "N": "Noun",
    "C": "Conjunction",
    "D": "Demonstrative Pronoun",
}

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

# Determine the part of speech based on the parse value, building a first column for the output TSV
def part_of_speech(value):
    """Column 1: part of speech from the leading parse character(s)."""
    # Extract the first three characters of the parse value to determine part of speech
    try:
        first = value[0]
    except IndexError:
        first = ""
    try:
        second = value[1]
    except IndexError:
        second = ""
    try:
        third = value[2]
    except IndexError:
        third = ""

    # Check if the first character is in the POS_MAP and return the corresponding part of speech
    if first in POS_MAP:
        return POS_MAP[first]
    
    # If the first character is not in the POS_MAP, check for specific combinations of characters to determine part of speech
    if first == "A":
        if second == "r":
            return "Article"
        if third == "j":
            return "Adjective"
        if third == "v":
            return "Adverb"
    elif first == "P":
        if second == "P":
            return "Personal Pronoun"
        if second == "r":
            if third == "e":
                return "Preposition"
            elif third == "t":
                return "Particle"
    elif first == "R":
        if third == "l":
            return "Relative Pronoun"
        elif third == "c":
            return "Reciprocal Pronoun"
        elif third == "f":
            return "Reflexive Pronoun"
    elif first == "I":
        if second == "P":
            return "Interrogative Pronoun"
        elif second == "" or second == " ":
            return "Interjection"
    elif first == "" or first == " ":
        return ""
    return "Undefined Part of Speech in speech function"  # fallback if no part of speech is determined

# Determine the case of the word based on the parse value
def choose_case(value):
    # Note: This function can be expanded to handle more complex parsing logic
    # If the value is empty or None, return a default message
    if not value:
        return "No value provided"
    
    # Check for specific characters in the value to determine the case of the word
    if "N" in value:
        return "Nominative"
    elif "A" in value:
        return "Accusative"
    elif "G" in value:
        return "Genitive"
    elif "D" in value:
        return "Dative"
    elif "V" in value:
        return "Vocative"
    return "Undefined Case"  # fallback if no case is determined

# Determine the case of the word based on the parse value and part of speech building a second column for the output TSV
def case(value):
    """Column 2: Cases
    - "N": Nominative
    - "A": Accusative
    - "G": Genitive
    - "D": Dative
    - "V": Vocative
    """
    # "V-": "Verb", no case
    # "V-*N*": "Infinitive", no case
    # "V-*P*-" or "V-*P*/*-": "Participle", yes case 
    
    # "Adv": "Adverb", no case
    # "Conj": "Conjunction" no case
    # "Prep": "Preposition", no case
    # "Prtcl": "Particle", no case
            
    # "N-": "Noun", yes case
    # "Art-": "Article", yes case
    # "Adj-": "Adjective", yes case# "DPro-": "Demonstrative Pronoun", yes case
    # "PPro-": "PersonalPronoun", yes case
    # "RelPro-": "Relative Pronoun", yes case
    # "RecPro-": "Reciprocal Pronoun", yes case
    # "RefPro-": "Reflexive Pronoun", yes case 
    # "IPro-": "Interrogative Pronoun", yes case
    # "DPro-": "Demonstrative Pronoun", yes case
    # "I": "Interjection", no case - Note none in 1john
    # "TODO" "Heb": "Hebrew Word", yes case - Note none in 1john
    # "TODO" "Aram": "Aramaic Word", yes case - Note none in 1john
   
    # Extract necessary characters from the parse value to determine part of speech and case
    try:
        firstTwo = value[0:2]
    except IndexError:
        firstTwo = ""
    try:
        third = value[2]
    except IndexError:
        third = ""
    try:
        forth = value[3]
    except IndexError:
        forth = ""
    try:
        fifth = value[4]
    except IndexError:
        fifth = ""
    try:
        sixth = value[5]
    except IndexError:
        sixth = ""
    try:
        seventh = value[6]
    except IndexError:
        seventh = ""
    try:
        eighth = value[7]
    except IndexError:
        eighth = ""
    try:
        ninth = value[8]
    except IndexError:
        ninth = ""
    
    # Note: Interjection has no case and will not be processed by first two since morph tag is a single "I"
    # if word is a conjunction, preposition, or particle, return empty string (no case)
    if firstTwo == "Co" or firstTwo == "Pr":
        return ""
    # if word is a verb, check if it is a participle that has case and return the case
    elif firstTwo == "V-":
        if forth == "P":
            if sixth == "-":
                return choose_case(seventh)
            else:
                return choose_case(ninth)
        else:
            return ""
    elif firstTwo == "Ad":
        # if word is an adverb, return empty string (no case)
        if third == "v":
            return "" 
        # if word is an adjective, return the case (yes case)  
        elif third == "j":
            return choose_case(fifth)
    # if word is a noun, return the case (yes case)
    elif firstTwo == "N-":
        return choose_case(third)
    # if word is an article, return the case (yes case)
    elif firstTwo == "Ar":
        return choose_case(fifth)
    # if word is a demonstrative pronoun, relative pronoun, personal pronoun, or interrogative pronoun, return the case (yes case)
    elif firstTwo == "DP":
        return choose_case(sixth)
    elif firstTwo == "Re":
        return choose_case(eighth)
    elif firstTwo == "PP":
        return choose_case(sixth)
    elif firstTwo == "IP":
        return choose_case(sixth)
    elif firstTwo == "" or firstTwo == "  ":
        return ""
    return "Undefined Part of Speech in Case function"  # fallback so a value is ALWAYS returned

# Main function to parse arguments, read input TSV, process data, and write output TSV
def main():
    # Parse command-line arguments
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("input", help="Path to input TSV file")
    parser.add_argument("-o", "--output", help="Output path (default: <input>_split.tsv)")
    parser.add_argument("--no-header", action="store_true",
                        help="Input file has no header row")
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
    col_idx = resolve_column(header, parse_column, has_header)
    
    # Process each row to generate new columns based on the specified functions
    new_cols = []
    for row in data:
        # Get the content from the chosen column and pass it to the new column functions 
        try:  
            value = row[col_idx]
        except IndexError:
            print(f"Warning: Row {row} does not have column index {col_idx}. Using empty string.")
            value = ""
            
        # Add two new columns: part of speech and Place holder second by calling the respective functions
        new_cols.append([part_of_speech(value), case(value)])

    # Write the output TSV with the new columns added to each row
    with open(output, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, delimiter="\t", quoting=csv.QUOTE_NONE,
                            quotechar=None, lineterminator="\n")

        # Write header row with new column names if input has a header
        if has_header:
            writer.writerow(header + ["Part of Speech", "Case"])

        # Write each row with its new columns
        for row, new in zip(data, new_cols):
            writer.writerow(row + new)

    print(f"Wrote {len(data)} rows with {len(new_cols[0]) if new_cols else 0} new columns to {output}")  

# Run the main function if this script is executed directly
if __name__ == "__main__":
    main()
 