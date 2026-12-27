#!/usr/bin/env python3
"""
bib_tools.py - everything for the Berean Interlinear Bible .docx in one script.
Python standard library only (no pip installs).

Only the direct body (verse) text of the .docx is ever read. Left out on purpose:
  * header / footer / footnote / endnote parts (only word/document.xml is parsed)
  * tables (title block, book navigation bar)
  * section headings (style "hdg", with their cross-references)
  * footnote paragraphs (style "foot") and cross-reference runs
  * front matter and chapter / book titles ("Matthew 2", "Mark", ...)

Subcommands
  merge  Takes the .docx and the Greek .tsv and writes the finished .tsv with three new columns at
         the end, matched word-for-word to the Greek in each row: the opening quotation marks that
         precede the word, the English gloss, and the punctuation (, . ; ? : ! closing quotes ...)
         that follows that Greek-English pair in the text.

Examples
  python bib_tools.py merge bib.docx bsb_nt_greek_sorted_interlinear.tsv
  python bib_tools.py merge bib.docx table.tsv -o finished.tsv --header "BIB English"
"""
import argparse
import re
import sys
import unicodedata
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

# --------------------------------------------------------------------------------------
# Reading the docx
# --------------------------------------------------------------------------------------
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
P, TBL, R = f"{{{W}}}p", f"{{{W}}}tbl", f"{{{W}}}r"
T, TAB, NBH = f"{{{W}}}t", f"{{{W}}}tab", f"{{{W}}}noBreakHyphen"
PSTYLE, RSTYLE, VAL = f"{{{W}}}pStyle", f"{{{W}}}rStyle", f"{{{W}}}val"

# Paragraph styles that hold the actual verse text (regular, indented/poetry, red-letter).
BODY_STYLES = {
    "reg", "indent1", "indent2", "indent1stline",
    "red", "indentred1", "indentred2", "indent1stlinered",
    "NormalWeb",
}
# Run styles inside a verse paragraph.
VERSE_NUM = {"reftext1"}   # the verse number
GLOSS = {"Hyperlink"}      # English interlinear gloss; anything else is the Greek text


def run_text(run):
    out = []
    for child in run:
        if child.tag == T:
            out.append(child.text or "")
        elif child.tag == TAB:
            out.append(" ")
        elif child.tag == NBH:
            out.append("-")
    return "".join(out)


def run_style(run):
    rpr = run.find(f"{{{W}}}rPr")
    if rpr is not None:
        rs = rpr.find(RSTYLE)
        if rs is not None:
            return rs.get(VAL)
    return None


def para_style(p):
    ppr = p.find(f"{{{W}}}pPr")
    if ppr is not None:
        ps = ppr.find(PSTYLE)
        if ps is not None:
            return ps.get(VAL)
    return None


def iter_body_paragraphs(docx_path):
    """Stream top-level <w:p> elements of <w:body> (skips tables and everything nested in them)."""
    with zipfile.ZipFile(docx_path) as z, z.open("word/document.xml") as f:
        depth = 0
        for event, el in ET.iterparse(f, events=("start", "end")):
            if event == "start":
                depth += 1
                continue
            # depth 3 = direct child of <w:body> (document=1, body=2)
            if depth == 3 and el.tag == P:
                yield el
            if depth == 3 and el.tag in (P, TBL):
                el.clear()  # keep memory flat on very large files
            depth -= 1


def body_runs(p):
    """Return [(run_style, text), ...] if the paragraph is body text, else None."""
    style = para_style(p)
    runs = [(run_style(r), run_text(r)) for r in p.iter(R)]
    has_gloss = any(s in GLOSS and t.strip() for s, t in runs)

    # Verse paragraphs are body text. Unstyled paragraphs count only if they carry
    # interlinear glosses (e.g. the quoted inscriptions); that excludes titles and front matter.
    if style in BODY_STYLES or (style is None and has_gloss):
        return runs
    return None


def split_glosses(raw):
    """Split the joined gloss text "(a b)(c)(-)" into ["a b", "c", "-"].
    Splits on "(" rather than matching pairs, so a gloss with a missing ")" in the source
    (it happens, e.g. Matthew 22:10) is still kept. Untranslated "(-)" / "()" becomes "-"."""
    out = []
    for chunk in raw.replace("\u00a0", " ").split("(")[1:]:
        item = re.sub(r"\s+", " ", chunk.split(")")[0]).strip()
        out.append("-" if item in ("", "-", "\u2011", "\u2010") else item)
    return out


# --------------------------------------------------------------------------------------
# merge: add the English gloss as the last column of the Greek TSV
#   * Greek word + English gloss pairs are read from the docx, in order.
#   * The Greek word of every TSV row that has one is compared with them in order
#     (ignoring accents, case and punctuation). Wherever the two texts differ, the script
#     re-synchronises and leaves the cell empty for rows with no identical Greek word in the
#     docx. Nothing is ever filled by position alone.
# --------------------------------------------------------------------------------------
def norm(s):
    """Greek word -> comparison key: letters only, no accents, lower case, final sigma = sigma."""
    s = unicodedata.normalize("NFD", s)
    s = "".join(c for c in s if unicodedata.category(c).startswith("L"))
    return s.lower().replace("\u03c2", "\u03c3")


def trailing_punct(region):
    """Punctuation that follows a Greek-English pair, taken from the text before the next word.
    Collects commas, periods, ; : ? ! em dashes, closing quotes ...; stops at an opening quote or
    bracket (that belongs to the next word) or at any other symbol."""
    out = []
    for ch in region:
        if ch.isspace():
            continue
        cat = unicodedata.category(ch)
        if cat in ("Ps", "Pi") or not cat.startswith("P"):
            break
        out.append(ch)
    return "".join(out)


def leading_region(text):
    """The part of `text` before its first letter (i.e. before the next Greek word begins)."""
    for k, ch in enumerate(text):
        if unicodedata.category(ch).startswith("L"):
            return text[:k]
    return text


def is_punct(ch):
    return unicodedata.category(ch).startswith("P")


def punct_after(text, next_word_follows):
    """Punctuation sitting between a gloss and the next Greek word.
    text = the Greek-side text after the gloss. If the next word follows, only the stand-alone
    tokens BEFORE that word count (an opening quote glued to the next word belongs to that word).
    Only real punctuation is kept: the word-order marker and similar symbols are not."""
    toks = text.replace("\u00a0", " ").split()
    if next_word_follows:
        idx = [n for n, t in enumerate(toks) if norm(t)]
        if idx:
            toks = toks[:idx[-1]]
    return "".join(ch for t in toks for ch in t if is_punct(ch))


def opening_quotes(token):
    """Opening quotation marks in front of a Greek word (before its first letter). Editorial
    brackets and the word-order markers « » are not quotation marks and are left out."""
    return "".join(ch for ch in leading_region(token) if ch in "\u201c\u2018\"'")


def docx_words(path):
    """Return ([(greek_word, english_gloss, punctuation_after, opening_quotes), ...]
    in document order, odd_count)."""
    words, odd = [], 0
    for p in iter_body_paragraphs(path):
        runs = body_runs(p)
        if runs is None:
            continue
        # Merge consecutive runs of the same kind: G = Greek/punctuation, E = English gloss.
        raw = []
        for s, t in runs:
            if s in VERSE_NUM:
                continue
            kind = "E" if s in GLOSS else "G"
            if raw and raw[-1][0] == kind:
                raw[-1][1] += t
            else:
                raw.append([kind, t])
        # Gloss-styled runs without "( )" are footnote call-letters (a, b, c ...): drop them, so the
        # Greek-side text around them (e.g. ".'" + footnote mark + '"') joins up again.
        groups = []
        for kind, text in raw:
            if kind == "E" and not split_glosses(text):
                continue
            if groups and groups[-1][0] == kind == "G":
                groups[-1][1] += text
            else:
                groups.append([kind, text])

        greek = ""
        for k, (kind, text) in enumerate(groups):
            if kind == "G":
                greek = text.replace("\u00a0", " ")
                continue
            glosses = split_glosses(text)
            toks = [x for x in greek.split() if norm(x)]
            nxt = groups[k + 1][1] if k + 1 < len(groups) and groups[k + 1][0] == "G" else ""
            follows = k + 2 < len(groups)       # another gloss (= another word) comes after
            punct = punct_after(nxt, follows)
            if len(glosses) == 1 and len(toks) == 1:
                words.append((toks[0], glosses[0], punct, opening_quotes(toks[0])))
            else:                    # not seen in this file; pair from the right as a best effort
                odd += 1
                pairs_ = list(zip(glosses[::-1], toks[::-1]))[::-1]
                for n, (g, tk) in enumerate(pairs_):
                    words.append((tk, g, punct if n == len(pairs_) - 1 else "", opening_quotes(tk)))
            greek = ""
    return words, odd


def align(D, T_, window=4, max_skip=30):
    """Walk two key lists in order. Returns (pairs [(t_index, d_index)], events).
    Each event = (kind, d_index, t_index, n) with kind 'docx-only', 'tsv-only' or 'different'."""
    i = j = 0
    pairs, events = [], []
    while i < len(D) and j < len(T_):
        if D[i] == T_[j]:
            pairs.append((j, i))
            i += 1
            j += 1
            continue
        found = None
        for k in range(1, max_skip + 1):
            for a, b, kind in ((k, 0, "docx-only"), (0, k, "tsv-only"), (k, k, "different")):
                if i + a > len(D) or j + b > len(T_):
                    continue
                n = min(window, len(D) - i - a, len(T_) - j - b)
                ok = (D[i + a:i + a + n] == T_[j + b:j + b + n]) if n > 0 else (
                    i + a == len(D) and j + b == len(T_))
                if ok:
                    found = (a, b, kind)
                    break
            if found:
                break
        if not found:
            raise RuntimeError(
                f"Could not re-synchronise near docx word #{i} / TSV Greek word #{j}: "
                f"docx {D[i:i + 5]} vs TSV {T_[j:j + 5]}")
        a, b, kind = found
        if kind == "different":
            # a block of the same length on both sides: words that ARE identical still pair up
            for m in range(a):
                if D[i + m] == T_[j + m]:
                    pairs.append((j + m, i + m))
                else:
                    events.append((kind, i + m, j + m, 1))
        else:
            events.append((kind, i, j, max(a, b)))
        i += a
        j += b
    if i < len(D):
        events.append(("docx-only", i, j, len(D) - i))
    if j < len(T_):
        events.append(("tsv-only", i, j, len(T_) - j))
    return pairs, events


def cmd_merge(args):
    tsv = Path(args.tsv)
    out_path = Path(args.output) if args.output else tsv.with_name(tsv.stem + "_interlinear_eng.tsv")

    with open(tsv, encoding="utf-8", newline="") as f:
        lines = f.read().splitlines()
    if not lines:
        sys.exit("TSV file is empty.")
    
    header, body = lines[0], [l.split("\t") for l in lines[1:]]
    ncols = header.count("\t") + 1
    bad = [n for n, r in enumerate(body, start=2) if len(r) != ncols]
    if bad:
        sys.exit(f"Line {bad[0]} does not have {ncols} columns; is this the right file?")

    # Greek words in the TSV (only rows that have one) + a verse label for the report.
    t_rows, keys, label_of_row, label = [], [], {}, ""
    for n, r in enumerate(body):
        if r[args.verse_col].strip():
            label = r[args.verse_col].strip()
        label_of_row[n] = label
        if r[args.greek_col].strip():
            t_rows.append(n)
            keys.append(norm(r[args.greek_col]))

    words, odd = docx_words(args.docx)
    D = [norm(w[0]) for w in words]
    pairs, events = align(D, keys)

    cells = [""] * len(body)
    puncts = [""] * len(body)
    quotes = [""] * len(body)
    for j, i in pairs:
        cells[t_rows[j]] = words[i][1].replace("\t", " ")
        puncts[t_rows[j]] = words[i][2].replace("\t", " ")
        quotes[t_rows[j]] = words[i][3]

    new_header = "\t".join([header, args.quote_header, args.header, args.punct_header])
    new_rows = []
    for r, q, c, pn in zip(body, quotes, cells, puncts):
        new_rows.append(r + [q, c, pn])

    # Write the complete New Testament TSV file
    with open(out_path, "w", encoding="utf-8", newline="\n") as out:
        out.write(new_header + "\n")
        for r in new_rows:
            out.write("\t".join(r) + "\n")

    # ---- report ----
    print(f"\nTSV rows: {len(body)} | rows with a Greek word: {len(keys)} | docx words: {len(D)}", file=sys.stderr)
    print(f"Punctuation after {sum(1 for x in puncts if x)} words | "
          f"Filled: {len(pairs)} cells | untranslated '-': {sum(1 for c in cells if c == '-')} | "
          f"Greek rows left empty: {len(keys) - len(pairs)} | docx words not placed: {len(D) - len(pairs)}",
          file=sys.stderr)
    print(f"Opening quotes before {sum(1 for x in quotes if x)} words", file=sys.stderr)
    if odd:
        print(f"Warning: {odd} docx spots had an unexpected word/gloss layout", file=sys.stderr)
    for kind, i, j, n in events:
        where = label_of_row[t_rows[j]] if j < len(t_rows) else "end"
        if kind == "docx-only":
            msg = "in docx only: " + ", ".join(words[x][0] for x in range(i, i + n))
        elif kind == "tsv-only":
            msg = "in TSV only (cell left empty): " + ", ".join(
                body[t_rows[x]][args.greek_col] for x in range(j, j + n))
        else:
            msg = ("different word (cell left empty): TSV " +
                   ", ".join(body[t_rows[x]][args.greek_col] for x in range(j, j + n)) +
                   " / docx " + ", ".join(words[x][0] for x in range(i, i + n)))
        print(f"  {where}: {msg}", file=sys.stderr)
    print(f"Wrote whole New Testament TSV to {out_path}", file=sys.stderr)


# --------------------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(description="Tools for the Berean Interlinear Bible .docx")
    sub = ap.add_subparsers(dest="command", required=True)

    m = sub.add_parser("merge", help="add the opening quotes, English gloss and punctuation as columns to the Greek TSV")
    m.add_argument("docx")
    m.add_argument("tsv")
    m.add_argument("-o", "--output", help="output .tsv (default: <tsv name>_interlinear_eng.tsv)")
    m.add_argument("--quote-header", default="BSB Interlinear BegQ",
                   help="name of the opening quotation mark column (placed before the English)")
    m.add_argument("--header", default="BSB Interlinear English", help="name of the English column")
    m.add_argument("--punct-header", default="BSB Interlinear Punc",
                   help="name of the punctuation column (comma, period, ... after the word/gloss pair)")
    m.add_argument("--greek-col", type=int, default=4, help="0-based column holding the Greek word (default 4)")
    m.add_argument("--verse-col", type=int, default=10, help="0-based column holding the verse label (default 10)")
    m.set_defaults(func=cmd_merge)

    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()