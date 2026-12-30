// Every available setting, shown at its default value.
// Copy this file, change what you want, and delete the rest.
/* ----- Page Settings ----- */
#let author = "Brenden Harrell"
#let documentTitle = "Revelation-A-LowStatic"   // PDF metadata, not the cover title
#let paper = "us-letter"                         // e.g. "a4", "a5"
#let fontSize = 16pt
#let fonts = ("Gentium Book Plus", "Noto Serif", "Noto Sans", "PT Serif")  // first available wins

/* ----- Required ----- */
#let title = "Revelation Level A"
#let data = csv("../bsb_resources/bsb_nt_interlinear_morph_books/Revelation.tsv", delimiter: "\t")

/* ----- Content ----- */
// ""          whole book
// "2"         all of chapter 2
// "2-3"       chapters 2 through 3
// "2:5"       a single verse
// "2:1-17"    verses within one chapter
// "2:18-3:6"  across chapters
#let verseRange = ""

// Use auto for the shared files, or load your own as shown
#let vocab = csv("../vocabulary_resources/brenden_gre_words.tsv", delimiter: "\t")
#let lexicon = csv("../vocabulary_resources/TBESG_Greek_Lexicon_small.tsv", delimiter: "\t")

/* ----- Reader Settings ----- */
#let caseColor = true          // color words by case
#let aspectTenseColor = false   // color words by aspect/tense
#let vocabInclude = true       // show vocab list words in Greek
#let addGlossary = true        // print the glossary

/* ----- Parts of Speech: (language, help level) ----- */
// Language: "Greek" or "English"
// Help level:
//   0 help word off
//   1 simplified (pronouns, particles and verbs grouped)
//   2 base categories (verbs: finite, infinitive, participle)
//   3 verbs split by mood
#let lang = (
  // Helper Family (Uninflected) Parts of Speech
  "Adverb": ("English", 1), // Adverb
  "Conjunction": ("English", 1), // Conjuction
  "Particle": ("English", 1), // Particle split from interrogative at level 2
  "Preposition": ("English", 1), // Preposition
  "Interjection": ("English", 1), // Interjection
  "Interrogative Particle": ("English", 1), // Interrogative Particle split from other particles at level 2

  // Noun Family (Case, Gender, Number) Parts of Speech
  "Article": ("English", 1), // Article
  "Adjective": ("English", 1), // Adjective
  "Demonstrative Pronoun": ("English", 1), // Demonstrative Pronoun split from other pronouns at level 2
  "Interrogative/Indefinite Pronoun": ("English", 1), // Interrogative/Indefinite Pronoun split from other pronouns at level 2
  "Noun": ("English", 1), // Noun
  "Reciprocal Pronoun": ("English", 1), // Reciprocal Pronoun split from other pronouns at level 2
  "Relative Pronoun": ("English", 1), // Relative Pronoun split from other pronouns at level 2

  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
  "Personal Pronoun": ("English", 1), //Personal Pronoun split from other pronouns at level 2
  "Reflexive Pronoun": ("English", 1), //Reflexive Pronoun split from other pronouns at level 2

  // Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
  // Infinite Verb Family (Aspect, Voice) Parts of Speech
  // Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
  // Level 1 simple verb helper for all verbs
  // Level 2 split into three main categories: finite, infinitive, and participle
  // Level 3 fully split into mood categories
  "Verb": ("English", 1),

  // Miscellaneous Parts of Speech
  "Hebrew Word": ("English", 1), // Hebrew Word
  "Indeclinable": ("English", 1), // Indeclinable
)

/* ----- Colors ----- */
#let colors = (
  "regular":rgb("100f0f"), // Regular Black - Flexoki black

  // Case Colors
  "Nominative":rgb("#ec8b49"), // Nominative - Orange - Flexoki orange-300 ec8b49
  "Accusative":rgb("#af3029"), // Accusative - Red - Flexoki red-600
  "Genitive": rgb("#3f8c68"), // Genintive - Green - custom color #3f8c68
  "Dative":rgb("#1a4f8c"), // Dative - Dark Blue - Flexoki blue-700
  "Vocative":rgb("#650275"), // Vocative - Purple - custom color #790f8a


  // Aspect/Tense Colors
  "Present":rgb("#bf3483"), // Present - Pink - Flexoki magenta-600
  "Imperfect":rgb("#2b78d1"), // Imperfect - Light Blue - custom light blue off flexoki blue-700
  "Future":rgb("#799c53"), // Future - Light Green 799c53
  "Aorist": rgb("#693501"),// Aorist - Brown custom color 693501
  "Perfect":rgb("#ad8301"), // Perfect - Gold - Flexoki yellow-600
  "Pluperfect":rgb("#61605c"), // Pluperfect - Silver - Flexoki base-600

)

