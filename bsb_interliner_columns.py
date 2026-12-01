"""Add BSB interlinear English + punctuation columns to a Greek word-table TSV.

The .odt holds one "(English word)punctuation" entry per GREEK word.
The TSV also contains spacer rows (no Greek text) after each verse.
Those spacer rows must be skipped, otherwise the English words drift
out of sync with the Greek rows.
"""
import re
import zipfile
import xml.etree.ElementTree as ET
import argparse
import csv
import sys

NEW_COLS = ["BSB Interlinear", "Inter PNC"]


def extract_english_text(odt_path):
    """Return a list of [word, punctuation] pairs, in document order."""
    with zipfile.ZipFile(odt_path, "r") as z:
        xml_content = z.read("content.xml")

    root = ET.fromstring(xml_content)
    raw_text = "".join(root.itertext())

    pattern = r'\(([^)]+)\)(?:[\s\u00A0]?([.,;:!?—–\-”"’\']+))?'
    matches = re.findall(pattern, raw_text)

    return [[w.replace("\u00A0", " ").strip(), p] for w, p in matches]


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("input", help="Path to input TSV file")
    parser.add_argument("odt", help="Path to the interlinear .odt file")
    parser.add_argument("-o", "--output", help="Output path (default: <input>_new.tsv)")
    parser.add_argument("--no-header", action="store_true",
                        help="Input file has no header row")
    parser.add_argument("--greek-col", type=int, default=4,
                        help="0-based column holding the Greek word; rows where it is "
                             "empty are spacer rows (default: 4)")
    args = parser.parse_args()

    output = args.output or args.input.rsplit(".", 1)[0] + "_new.tsv"
    has_header = not args.no_header

    with open(args.input, newline="", encoding="utf-8") as f:
        rows = list(csv.reader(f, delimiter="\t", quoting=csv.QUOTE_NONE))
    if not rows:
        sys.exit("Input file is empty.")

    header = rows[0] if has_header else None
    data = rows[1:] if has_header else rows

    # If the file already has the new columns from an earlier run, drop them
    if header and header[-2:] == NEW_COLS:
        header = header[:-2]
        data = [r[:-2] for r in data]

    wordlist = extract_english_text(args.odt)

    # Walk the rows in order. Only rows that contain Greek consume the next
    # English entry; spacer rows get empty cells.
    greek_rows = sum(1 for r in data if len(r) > args.greek_col and r[args.greek_col].strip())
    if greek_rows != len(wordlist):
        print(f"WARNING: {greek_rows} Greek rows but {len(wordlist)} English entries "
              f"in the .odt - alignment may be off.", file=sys.stderr)

    out_rows = []
    pos = 0
    for row in data:
        has_greek = len(row) > args.greek_col and row[args.greek_col].strip()
        if has_greek and pos < len(wordlist):
            out_rows.append(row + wordlist[pos])
            pos += 1
        else:
            out_rows.append(row + ["", ""])

    with open(output, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, delimiter="\t", quoting=csv.QUOTE_NONE,
                            quotechar=None, lineterminator="\n")
        if header:
            writer.writerow(header + NEW_COLS)
        writer.writerows(out_rows)

    print(f"Wrote {len(out_rows)} rows to {output} "
          f"({pos} English entries placed, {len(wordlist) - pos} unused)")


if __name__ == "__main__":
    main()