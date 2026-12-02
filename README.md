# Low-Static-Original-Language-Bible-Reader

So much of second language learning has you reading all kinds of rules and lists and paradigms that you can forget what the point of it all is. To read Scripture in its original language. But the amount of work to finally be able to read just a little makes it feel like an impossible task. This reader is designed to let you read Scripture normally while slowly learning more and more Greek words and grammar untranslated. This allows for familiarization with core Greek vocabulary in its native context as well as the real language syntax rather than the abstract rules and charts you find in normal language learning books.

The core principles of these readers are:

Using what you know (English) to learn what you want to know (Greek).
Only work with enough complexity that you can hold it in your working memory. Once you are comfortable and have "acquired" familiarity with a set of grammar or vocabulary those elements will be living in your long term memory freeing up space to take on new complexity without being overwhelmed.
Use what you are learning to help reinforce what you have learned before. Rather than treating things as isolated ideas or rules. Think of the progression as a tree growing upwards. Each new thing should be rooted and help solidify what was learned previously. Reading allows you to do that by eventually seeing everything together in its real context.

# Data Preparation Steps

Soure: **BSB_Translation Table**

* Download in TSV Format
* Split Table by Book - *Script Needed*
* Reorder by Original Language - *Script Needed*
  * Reposition Verse Id to begining of verse with new order
* Result: *Individual Book_BSB_Translation Table _Original Language Order*


Source: **BSB_Interlinear**

* Dowload as .DOCX file
* Save to .odt format - *Used Editor* - *Script Needed*
* Split by Book - *Used Editor* - *Script Needed*
* Result: *Individual Book_BSB_Interlinear*


Source: **Individual Book_BSB_Interlinear**

* Remove headings, footnotes, and all other nontextual elements - *Used Editor* - *Script Needed*
* Result: *Individual Book_BSB_Interlinear_Cleaned*


Source: **Individual Book_BSB_Translation Table _Original Language Order**

* Prune Uneeded Columns - *Script Needed*
* Add Interlinear Translation Columns
  * *Script: **bsb-interlinear-columns.py*** (input: Translation Table, and Interlinear) (output: New Translation Table)
* Split Morphology Codes into Individual Columns
  * *Script: **greek-pasre-columns.py*** (input: Translation Table) (output: New Translation Table)
* Result: *Individual Book_BSB_Translation Table _Original Language Order_Interlinear_Morphology*
