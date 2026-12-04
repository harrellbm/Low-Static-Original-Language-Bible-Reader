import csv
import re

input_file = "TBESG - Translators Brief lexicon of Extended Strongs for Greek - STEPBible.org CC BY.txt"
output_file = "TBESG_Greek_Lexicon.tsv"

# Regex to match data rows starting with 'G' followed by digits and optional letters (e.g., G0001, G0001G)
entry_pattern = re.compile(r"^G\d+[A-Z]?\t")

with open(input_file, "r", encoding="utf-8") as infile, open(
    output_file, "w", encoding="utf-8", newline=""
) as outfile:
    # Use delimiter="\t" for TSV output
    writer = csv.writer(outfile, delimiter="\t")
    
    for line in infile:
        # Strip trailing newline characters without stripping leading/trailing tabs
        clean_line = line.rstrip("\r\n")
        
        # Capture the header row
        if clean_line.startswith("eStrong\tdStrong"):
            headers = clean_line.split("\t")
            writer.writerow(headers)
            
        # Capture all lexicon entry rows
        elif entry_pattern.match(clean_line):
            row = clean_line.split("\t")
            writer.writerow(row)

print(f"Successfully converted '{input_file}' to '{output_file}'.")