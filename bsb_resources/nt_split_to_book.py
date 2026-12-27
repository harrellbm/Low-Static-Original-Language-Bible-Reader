#!/usr/bin/env python3
"""Split a New Testament TSV file into one TSV file per book.

The file needs a header row with a 'VerseId' column that is filled in on the first row
of each verse (e.g. "Matthew 1:1"). Rows are copied exactly as they appear in the input,
and each book file gets the same header. Python standard library only.

Examples
  python bsb-split-books.py bsb_new_testament_greek_sorted.tsv
  python bsb-split-books.py table_interlinear_eng.tsv -o nt_books_interlinear_english
"""
import argparse
import sys
from pathlib import Path


def split_books(tsv_path, books_dir):
    # newline="" keeps the original line endings, so rows are written back unchanged
    with open(tsv_path, encoding="utf-8", newline="") as f:
        lines = f.readlines()
    if not lines:
        sys.exit("TSV file is empty.")

    header = lines[0]
    columns = header.rstrip("\r\n").split("\t")
    if "VerseId" not in columns:
        sys.exit("No 'VerseId' column found in the header row.")
    verse_id_idx = columns.index("VerseId")

    books_data = {}
    current_book = "Unknown"

    for line in lines[1:]:
        row = line.rstrip("\r\n").split("\t")
        if row == [""]:
            continue
        # A filled VerseId starts a verse; everything before its last space is the book name
        v_id = row[verse_id_idx].strip() if verse_id_idx < len(row) else ""
        if v_id:
            parts = v_id.split()
            current_book = " ".join(parts[:-1]) if len(parts) > 1 else parts[0]
        books_data.setdefault(current_book, []).append(line)

    books_dir.mkdir(parents=True, exist_ok=True)
    for book_name, rows in books_data.items():
        safe_book_name = book_name.replace(" ", "_").replace("/", "_")
        book_filename = books_dir / f"{safe_book_name}.tsv"
        with open(book_filename, "w", encoding="utf-8", newline="") as out:
            out.write(header)
            out.writelines(rows)
        print(f"  -> Exported book: {book_name} ({len(rows)} rows) to {book_filename}")

    print(f"\nSaved {len(books_data)} book files in '{books_dir}/'")


def main():
    ap = argparse.ArgumentParser(description="Split a New Testament TSV file into individual books")
    ap.add_argument("tsv", help="New Testament .tsv file")
    ap.add_argument("-o", "--books-dir",
                    help="output directory (default: <tsv name>_books, next to the input)")
    args = ap.parse_args()

    tsv = Path(args.tsv)
    books_dir = Path(args.books_dir) if args.books_dir else tsv.with_name(tsv.stem + "_books")
    split_books(tsv, books_dir)


if __name__ == "__main__":
    main()