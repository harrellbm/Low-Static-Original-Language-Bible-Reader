import csv
import re
import unicodedata

lexicon_file = "TBESG_Greek_Lexicon.tsv"
core_list_file = "greek_core_list.csv"
output_file = "greek_core_list_strongs.csv"

# Normalize Greek text to ensure consistent matching
def normalize_greek(text):
    # Normalize Unicode (NFC converts Greek oxia accents to standard tonos)
    return unicodedata.normalize("NFC", text.strip())


# 1. Build a lookup dictionary: {greek_word: ["G0001", ...]}
strongs_lookup = {}
with open(lexicon_file, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f, delimiter="\t")
    for row in reader:
        code = row["eStrong"].strip()  # Change to "dStrong" or "uStrong" if preferred
        # Split comma-separated variants in the lexicon (e.g., "α, Ἀλφα")
        for variant in row["Greek"].split(","):
            word = normalize_greek(variant)
            # Only add the code if it's not already in the list for that word
            if word and code not in strongs_lookup.setdefault(word, []):
                strongs_lookup[word].append(code)


def extract_lemma(headword):
    # Remove parenthetical notes and grab the first principal part / lemma
    cleaned = re.sub(r"\(.*?\)", "", normalize_greek(headword)).strip()
    # Split on commas, slashes, ellipses, whitespace, or multiple periods and return the first part
    return re.split(r"[,/…\s]+|\.{2,}", cleaned)[0].strip()


# 2. Look up each headword in greek_core_list.csv and write the updated CSV
with open(core_list_file, "r", encoding="utf-8") as infile, open(
    output_file, "w", encoding="utf-8", newline=""
) as outfile:
    reader = csv.DictReader(infile)
    fieldnames = reader.fieldnames + ["Strongs"]
    writer = csv.DictWriter(outfile, fieldnames=fieldnames)
    writer.writeheader()

    for row in reader:
        lemma = extract_lemma(row["Headword"])
        codes = strongs_lookup.get(lemma, [])
        row["Strongs"] = ", ".join(codes)
        writer.writerow(row)

print(f"Saved updated file to '{output_file}'.")