# Low-Static-Original-Language-Bible-Reader

So much of second language learning has you reading all kinds of rules and lists and paradigms that you can forget what the point of it all is. To read Scripture in its original language. But the amount of work to finally be able to read just a little makes it feel like an impossible task. This reader is designed to let you read Scripture normally while slowly learning more and more Greek words and grammar untranslated. This allows for familiarization with core Greek vocabulary in its native context as well as the real language syntax rather than the abstract rules and charts you find in normal language learning books.

The core principles of these readers are:

- Using what you know (English) to learn what you want to know (Greek).
- Only work with enough complexity that you can hold it in your working memory. Once you are comfortable and have "acquired" familiarity with a set of grammar or vocabulary those elements will be living in your long term memory freeing up space to take on new complexity without being overwhelmed.
- Use what you are learning to help reinforce what you have learned before. Rather than treating things as isolated ideas or rules. Think of the progression as a tree growing upwards. Each new thing should be rooted and help solidify what was learned previously. Reading allows you to do that by eventually seeing everything together in its real context.

# Data Preparation Steps

There are four main sources for this project:

1. Translation Table - Used as the base for organizing everything.
2. Interlinear - Used to suppliment the translation table with a literal english translation.
3. Lexicon - Used to auto generate a glossary for words not in a vocab list.
4. Vocab Word Lists - Used to leave specific words untransalted that are being learned as well as auto generate a glossary for them.

## Specific Source Processing

Soure: **BSB_Translation Table** - Source Site: [berean.bible/downloads.htm](https://berean.bible/downloads.htm)

* Download in TSV Format
* Process the BSB translation table and split it into Old and New Testaments.

  * For the new testament: it removes the 'Heb Sort' column,
  * Regularizes the 'Str Grk' numbers to match the lexicon format (e.g., G0976),
  * Reorders the New Testament by Greek word order,
  * Repositions Verse-Ids to the start of each verse's rows,
  * Saves a complete NT file, as well as saving individual book files.
  * *Script:* **bsb-table-base-prep.py** (input: tsv transaltion table)
* **Results:** *Old Testement Translation Table.tsv* (no alterations just seperated);

  * *Processed New Testament Translation Table.tsv* (with all of the alterations mentioned above);
  * *Processed Individual Book Translation Table.tsv* (carries over the alterations from the full NT file);

Source: **BSB_Interlinear** - Source Site: [berean.bible/downloads.htm](https://berean.bible/downloads.htm)

* Dowload as .DOCX file
* Merge the Interlinear.docx and the full New Testament Translation Table.tsv

  * Accomplished by adding two new columns to the end of the tsv file. One for the Interlinear english, the other for puncuation,
  * Script matches word-for-word to the Greek in each row: the English gloss, and the punctuation (, . ; ? : ! quotes ...) that follows that Greek-English pair in the text.
  * TODO: there is a small bug that does not grab opening quotatoin marks.
  * *Script:* **bsb-interlinear-columns.py** (input: processed tsv translation table and interlinear.docx)
* **Alignment discrepences** (cells left empty in output tsv interlinear column). Manually merged  regular BSB english into the following columns.

  * Mark 1:1: in TSV only (cell left empty): τοῦ
  * Mark 2:12: different word (cell left empty): TSV ἐναντίον / docx ἔμπροσθεν
  * Luke 11:3: in docx only: τὸ
  * John 5:2: different word (cell left empty): TSV Βηθεσδά / docx Βηθζαθά
  * Acts 5:33: different word (cell left empty): TSV ἐβουλεύοντο / docx ἐβούλοντο
  * Acts 18:7: different word (cell left empty): TSV Τίτου / docx Τιτίου
  * Acts 20:21: in TSV only (cell left empty): Χριστόν
  * Hebrews 11:13: different word (cell left empty): TSV λαμβάνω / docx κομισάμενοι
  * 2 Peter 2:15: different word (cell left empty): TSV Βεώρ / docx Βοσὸρ*
  * Revelation 17:5: different word (cell left empty): TSV Η / docx Ο*
  * Revelation 17:5: different word (cell left empty): TSV Η / docx Ο*
* **Results:** *Processed New Testament Translation Table with Aligned English Interlinear.tsv (with all of the alterations mentioned above);*

Source: **Processed_BSB_Translation_Table_with_Aligned_English_Interlinear**

* Split Morphology Codes into Individual Columns
  * *Script: **greek-pasre-columns.py*** (input: Translation Table)
* Result: *Processed_BSB_Translation Table _with_Interlinear_Morphology.tsv*

Source: P**rocessed_BSB_Translation Table _with_Interlinear_Morphology**

- TODO: Strip out splitting logic from the other scripts and have a dedicated script that takes in a full testament translation table and splits it into books. Make it usable for NT and OT.

Source: **TBESG - Translators Brief lexicon of Extended Strongs for Greek** - Source Site: [github.com/STEPBible/STEPBible-Data/tree/master](https://github.com/STEPBible/STEPBible-Data/tree/master)

- Dowloaded in txt format
- Convert from text file to TSV file
  - Script: **TBESG-convert-tsv.py** (input: text file)
- Result: *TBESG_Greek_Lexicon.tsv*
- Manually delete "Abbot-Smith" column since it is unused and makes up over two thirds of the original file size.
- Result: *TBESG_Greek_Lexicon_small.tsv*

Source: **Various Vocab Lists**

- TODO: write out full steps used for making vocabulary lists.
- TODO: list all vocab lists and sources
