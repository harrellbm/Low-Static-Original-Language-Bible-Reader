"""Add BSB interlinear English + punctuation columns to a Greek word-table TSV.
The .docx holds one "(English word)punctuation" entry per GREEK word in the
body text. The TSV also contains spacer rows (no Greek text) after each verse.
Those spacer rows must be skipped, otherwise the English words drift out of
sync with the Greek rows.
"""
import csv
import re
import sys
import zipfile
import xml.etree.ElementTree as ET

# --- HARDCODED FILE PATHS ---
INPUT_TSV = "bsb_new_testament_greek_sorted.tsv"
DOCX_PATH = "bsb_interlinear_unaltered.docx"
OUTPUT_TSV = "bsb_nt_greek_sorted_interlinear.tsv"

# --- SETTINGS ---
GREEK_COL = 4       # Column index holding the Greek word (0-based)
HAS_HEADER = True   # True if the TSV has a header row

NEW_COLS = ["BSB Interlinear", "Inter PNC"]
W_NS = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"

# Paragraph styles to exclude (section headings with cross-references & footnotes)
SKIP_STYLES = {"hdg", "foot"}

# Matches innermost (...) and any punctuation directly following ')'
ENTRY_PATTERN = re.compile(
    r'\(([^()]*?)(?:\)|(?=\s+[\u0370-\u03FF\u1F00-\u1FFF]))([.,;:!?—–\-”"’\']*)'
)

# Regex to detect stray Greek words outside parentheses or unformatted blocks
GREEK_WORDS = ["τοῦτον", "σου"]


def extract_english_text(docx_path):
    print(f"Extracting English text from {docx_path}...")
    """Return a list of [word, punctuation] pairs from body text, in document order."""
    with zipfile.ZipFile(docx_path, "r") as z:
        xml_content = z.read("word/document.xml")

    # Parse the XML and extract text from <w:p> elements, skipping titles, headings, and footnotes.
    root = ET.fromstring(xml_content)
    in_body = False
    entries = []

    for p in root.iter(f"{W_NS}p"):
        text = "".join(p.itertext())
        stripped = text.strip()
        if not stripped:
            continue

        # Skip title page, copyright, and preface until the New Testament text begins
        if not in_body:
            if stripped == "Matthew":
                in_body = True
            continue

        p_style = p.find(f".//{W_NS}pStyle")
        style = p_style.attrib.get(f"{W_NS}val", "") if p_style is not None else ""

        # Skip section headings (which hold the reference parentheses) and footnotes
        if style in SKIP_STYLES:
            continue

        for word, punct in ENTRY_PATTERN.findall(text):
            clean_word = word.replace("\u00A0", " ").strip()
            
            # Guard check: Ignore if the extracted string is actually a stray Greek word
            if clean_word in GREEK_WORDS:
                continue

            if clean_word == "":
                clean_word = "-"  # Placeholder for empty glosses

            entries.append([clean_word, punct])

    return entries


def main():
    try:
        with open(INPUT_TSV, newline="", encoding="utf-8") as f:
            rows = list(csv.reader(f, delimiter="\t", quoting=csv.QUOTE_NONE))
    except FileNotFoundError:
        sys.exit(f"Error: Could not find input file '{INPUT_TSV}'.")

    if not rows:
        sys.exit("Input file is empty.")

    header = rows[0] if HAS_HEADER else None
    data = rows[1:] if HAS_HEADER else rows

    # If the file already has the new columns from an earlier run, drop them
    if header and header[-2:] == NEW_COLS:
        header = header[:-2]
        data = [r[:-2] for r in data]

    wordlist = extract_english_text(DOCX_PATH)

    # Count how many rows actually contain a Greek word
    greek_row_indices = [
        i for i, r in enumerate(data)
        if len(r) > GREEK_COL and r[GREEK_COL].strip() and not r[GREEK_COL].startswith("NaN")
    ]

    print(f"Found {len(greek_row_indices)} Greek rows in TSV and {len(wordlist)} English entries in DOCX.")

    out_rows = [list(r) for r in data]
    
    # Initialize new columns as empty strings for all rows
    for r in out_rows:
        r.extend(["", ""])

    # Map English entries strictly to rows containing Greek words in order
    pos = 0
    for idx in greek_row_indices:
        if pos < len(wordlist):
            out_rows[idx][-2] = wordlist[pos][0]  # BSB Interlinear
            out_rows[idx][-1] = wordlist[pos][1]  # Inter PNC
            pos += 1

    with open(OUTPUT_TSV, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(
            f,
            delimiter="\t",
            quoting=csv.QUOTE_NONE,
            quotechar=None,
            lineterminator="\n",
        )
        if header:
            writer.writerow(header + NEW_COLS)
        writer.writerows(out_rows)

    print(
        f"Successfully wrote {len(out_rows)} rows to {OUTPUT_TSV} "
        f"({pos} English entries aligned)."
    )


if __name__ == "__main__":
    main()