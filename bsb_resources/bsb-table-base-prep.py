import csv
import os

def process_and_split_bsb_bible(input_filepath):
    """
    Splits the BSB table into Old/New Testaments, removes the 'Heb Sort' column,
    reorders the New Testament by Greek word order, repositions VerseIds, saves 
    the complete files, and splits the New Testament into individual files per book.
    """
    print(f"Loading data from {input_filepath}...")
    
    with open(input_filepath, mode='r', encoding='utf-8') as f:
        reader = csv.reader(f, delimiter='\t')
        # Read the header row
        header = next(reader)
        
        # 1. Identify necessary column indices from original header
        heb_sort_idx = header.index('Heb Sort')
        greek_sort_idx = header.index('Greek Sort')
        heb_strong_idx = header.index('Str Heb')
        greek_strong_idx = header.index('Str Grk')
        lang_idx = header.index('Language')
        verse_idx = header.index('Verse')
        verse_id_idx = header.index('VerseId')
        
        ot_rows = []
        nt_rows = []
        
        for row in reader:
            if not row:
                continue
            lang = row[lang_idx]
            if lang == 'Greek':
                nt_rows.append(row)
            else:
                ot_rows.append(row)
                
    print(f"Old Testament rows (Hebrew): {len(ot_rows)}")
    print(f"New Testament rows (Greek): {len(nt_rows)}")
    
    # 2. Reorder New Testament by the Greek word order column ('Greek Sort')
    print("Sorting New Testament rows by Greek word order...")
    # Sort the NT rows based on the Greek Sort column, treating empty values as 0.0
    nt_rows.sort(key=lambda r: float(r[greek_sort_idx]) if r[greek_sort_idx].strip() else 0.0)
    
    # 3. Reposition VerseIds to the start of each verse's rows
    verse_id_map = {}
    for row in nt_rows:
        v_num = row[verse_idx]
        v_id = row[verse_id_idx]
        # Build a mapping of verse numbers to their corresponding VerseIds
        if v_id and v_id.strip() and v_num not in verse_id_map:
            verse_id_map[v_num] = v_id
            
    prev_verse = None
    for row in nt_rows:
        current_verse = row[verse_idx]
        # If the current verse is different from the previous one, assign the corresponding VerseId; otherwise, leave it blank
        if current_verse != prev_verse:
            row[verse_id_idx] = verse_id_map.get(current_verse, '')
            prev_verse = current_verse
        else:
            row[verse_id_idx] = ''
            
    # 4. Remove the 'Heb Sort' and 'Str Heb' columns from both header and all rows
    # Create a new header without the 'Heb Sort' column
    new_header = [col for idx, col in enumerate(header) if idx != heb_sort_idx and idx != heb_strong_idx]
    
    def strip_heb_sort(rows_list):
        cleaned_rows = []
        for r in rows_list:
            # Remove the 'Heb Sort' and 'Str Heb' columns from each row
            cleaned_row = [val for idx, val in enumerate(r) if idx != heb_sort_idx and idx != heb_strong_idx]
            cleaned_rows.append(cleaned_row)
        return cleaned_rows

    nt_rows_clean = strip_heb_sort(nt_rows)
    
    # Recalculate verse id index to use later because of the new header structure (since column indices shifted left by 2)
    new_verse_id_idx = new_header.index('VerseId')
    
    # Save complete Old and New Testament files
    ot_output = 'bsb_old_testament.tsv'
    nt_output = 'bsb_new_testament_greek_sorted.tsv'
    
    with open(ot_output, mode='w', encoding='utf-8', newline='') as f:
        writer = csv.writer(f, delimiter='\t')
        writer.writerow(header)
        writer.writerows(ot_rows)
        
    with open(nt_output, mode='w', encoding='utf-8', newline='') as f:
        writer = csv.writer(f, delimiter='\t')
        writer.writerow(new_header)
        writer.writerows(nt_rows_clean)
        
    print(f"\n[Saved] Old Testament -> {ot_output}")
    print(f"[Saved] Complete New Testament (Heb Sort removed) -> {nt_output}")
    
    # 5. Split the New Testament by book
    books_dir = 'nt_books_greek_sorted'
    os.makedirs(books_dir, exist_ok=True)
    
    books_data = {}
    current_book = "Unknown"
    
    for row in nt_rows_clean:
        v_id = row[new_verse_id_idx]
        # Determine the current book based on the VerseId; if it has a value, extract the book name from it
        if v_id and v_id.strip():
            parts = v_id.strip().split()
            if len(parts) > 1:
                current_book = " ".join(parts[:-1])
            else:
                current_book = parts[0]
                
        if current_book not in books_data:
            books_data[current_book] = []
        books_data[current_book].append(row)
        
    # Export each book to its own TSV file
    for book_name, rows in books_data.items():
        safe_book_name = book_name.replace(' ', '_').replace('/', '_')
        book_filename = os.path.join(books_dir, f"{safe_book_name}.tsv")
        
        with open(book_filename, mode='w', encoding='utf-8', newline='') as f:
            writer = csv.writer(f, delimiter='\t')
            writer.writerow(new_header)
            writer.writerows(rows)
        print(f"  -> Exported book: {book_name} ({len(rows)} rows) to {book_filename}")

    print(f"\nAll New Testament books successfully processed, reordered, stripped of 'Heb Sort', and saved in: '{books_dir}/'")

if __name__ == '__main__':
    input_file = 'bsb_tables_Unaltered.tsv'
    process_and_split_bsb_bible(input_file)