import csv
import os

def process_and_split_bsb_bible(input_filepath):
    """
    Splits the BSB table into Old/New Testaments, reorders the New Testament 
    by Greek word order, repositions VerseIds, saves the complete files, 
    and splits the New Testament into individual files per book using standard library.
    """
    print(f"Loading data from {input_filepath}...")
    
    with open(input_filepath, mode='r', encoding='utf-8') as f:
        reader = csv.reader(f, delimiter='\t')
        header = next(reader)
        
        # Find column indices
        lang_idx = header.index('Language')
        greek_sort_idx = header.index('Greek Sort')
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
                
    print(f"Old Testament/Aramaic rows: {len(ot_rows)}")
    print(f"New Testament rows (Greek): {len(nt_rows)}")
    
    # 2. Reorder New Testament by the Greek word order column ('Greek Sort')
    # Greek Sort is numeric, so we convert it to float/int for correct sorting
    print("Sorting New Testament rows by Greek word order...")
    nt_rows.sort(key=lambda r: float(r[greek_sort_idx]) if r[greek_sort_idx].strip() else 0.0)
    
    # 3. Reposition VerseIds to the start of each verse's rows
    # First, map each Verse identifier to its original VerseId
    verse_id_map = {}
    for row in nt_rows:
        v_num = row[verse_idx]
        v_id = row[verse_id_idx]
        if v_id and v_id.strip() and v_num not in verse_id_map:
            verse_id_map[v_num] = v_id
            
    # Clear and reposition VerseId
    prev_verse = None
    for row in nt_rows:
        current_verse = row[verse_idx]
        if current_verse != prev_verse:
            # First row of this verse gets the VerseId if available
            row[verse_id_idx] = verse_id_map.get(current_verse, '')
            prev_verse = current_verse
        else:
            # Subsequent rows of the same verse have empty VerseId
            row[verse_id_idx] = ''
            
    # Save complete Old and New Testament files
    ot_output = 'old_testament_sorted.tsv'
    nt_output = 'new_testament_greek_sorted.tsv'
    
    with open(ot_output, mode='w', encoding='utf-8', newline='') as f:
        writer = csv.writer(f, delimiter='\t')
        writer.writerow(header)
        writer.writerows(ot_rows)
        
    with open(nt_output, mode='w', encoding='utf-8', newline='') as f:
        writer = csv.writer(f, delimiter='\t')
        writer.writerow(header)
        writer.writerows(nt_rows)
        
    print(f"\n[Saved] Old Testament -> {ot_output}")
    print(f"[Saved] Complete New Testament -> {nt_output}")
    
    # 4. Final Step: Split the New Testament by book
    books_dir = 'nt_books_greek_sorted'
    os.makedirs(books_dir, exist_ok=True)
    
    # We group rows by book name using forward-filled VerseIds to determine book transitions
    books_data = {}
    current_book = "Unknown"
    
    for row in nt_rows:
        v_id = row[verse_id_idx]
        if v_id and v_id.strip():
            # Extract book name (everything before the last space/chapter number)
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
            writer.writerow(header)
            writer.writerows(rows)
        print(f"  -> Exported book: {book_name} ({len(rows)} rows) to {book_filename}")

    print(f"\nAll New Testament books successfully split and saved in folder: '{books_dir}/'")

if __name__ == '__main__':
    input_file = 'bsb_tables_Unaltered.tsv'
    process_and_split_bsb_bible(input_file)