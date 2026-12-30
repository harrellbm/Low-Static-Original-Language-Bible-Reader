// render-book.typ: the core file. This is the one you compile.
// Change the import line below to build a different reader.
#import "all-settings.typ" as settings

// Any setting the file leaves out keeps its default (see defaultSettings below).
// File paths inside a settings file are relative to that settings file.

/* ============================================================
   Constants
   ============================================================ */
// Shared files used when a settings file doesn't supply its own
#let defaultVocabPath = "../vocabulary_resources/greek_top50.tsv"
#let defaultLexiconPath = "../vocabulary_resources/TBESG_Greek_Lexicon_small.tsv"

// Data Columns Needed from TSV file
#let verseid = 10
#let strongid = 9
#let greCol = 4

#let begQuoteCol = 21
#let engCol = 22
#let engPuncCol = 23

#let speechCol = 24
#let caseCol = 25
#let gendCol = 26
#let numCol = 27
#let persCol = 28
#let aspectTenseCol = 29
#let moodCol = 30
#let voiceCol = 31
#let degCol = 32 

// Vocab Columns needed from TSV file
#let vocabWordCol = 0
#let vocabGlossCol = 1
#let vocabStrCol = 2
#let vocabIncludeCol = 6

// Lexicon Columns needed from TSV file
#let strongsLex = 0
#let greekLex = 3
#let glossLex = 6

#let defaultLangSettings = (
  // Helper Family (Uninflected) Parts of Speech
  "Adverb": ("English", 1), // Adverb
  "Conjunction": ("Greek", 0), // Conjuction
  "Particle": ("Greek", 1), // Particle split from interrogative at level 2
  "Preposition": ("Greek", 0), // Preposition
  "Interjection": ("English", 1), // Interjection
  "Interrogative Particle": ("English", 1), // Interrogative Particle split from other particles at level 2

  // Noun Family (Case, Gender, Number) Parts of Speech
  "Article": ("Greek", 0), // Article
  "Adjective": ("English", 2), // Adjective
  "Demonstrative Pronoun": ("English", 2), // Demonstrative Pronoun split from other pronouns at level 2
  "Interrogative/Indefinite Pronoun": ("English", 2), // Interrogative/Indefinite Pronoun split from other pronouns at level 2
  "Noun": ("English", 2), // Noun
  "Reciprocal Pronoun": ("English", 2), // Reciprocal Pronoun split from other pronouns at level 2
  "Relative Pronoun": ("English", 2), // Relative Pronoun split from other pronouns at level 2

  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
  "Personal Pronoun": ("English", 1), //Personal Pronoun split from other pronouns at level 2
  "Reflexive Pronoun": ("English", 1), //Reflexive Pronoun split from other pronouns at level 2

  // Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
        // Infinite Verb Family (Aspect, Voice) Parts of Speech
        // Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
        // Level 1 simple verb helper for all verbs
        // Level 2 split into three main categories: finite, infinitive, and participle
        // Level 3 fully split into mood categories
  "Verb": ("English", 2),
  
  // Miscellaneous Parts of Speech    
  "Hebrew Word": ("English", 1), // Hebrew Word
  "Indeclinable": ("English", 1), // Indeclinable
)

// Colors to help identify a word's case (nouns) or aspect (verbs)
#let defaultTextColors = (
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

#let pronouns = (
  "Demonstrative Pronoun", "Interrogative/Indefinite Pronoun", "Reciprocal Pronoun",
  "Relative Pronoun", "Personal Pronoun", "Reflexive Pronoun",
)
#let particles = ("Particle", "Interrogative Particle")

/* ============================================================
   Settings
   ============================================================ */
#let defaultSettings = (
  // Content
  title: "Default Title",
  data: none,              // required: rows from csv(..., delimiter: "\t")
  verseRange: "",          // "2", "2-3", "2:5", "2:1-17", "2:18-3:6"
  vocab: auto,             // rows, or auto for the shared list
  lexicon: auto,           // rows, or auto for the shared lexicon
  // Reader
  caseColor: true,
  aspectTenseColor: true,
  vocabInclude: true,
  addGlossary: true,
  lang: (:),               // only the parts of speech you want to change
  colors: (:),             // only the colors you want to change
  // Page
  author: "Brenden Harrell",
  documentTitle: "Low-Static Greek Reader",
  paper: "us-letter",
  fontSize: 16pt,
  fonts: ("Gentium Book Plus", "Noto Serif", "Noto Sans", "PT Serif"),
)

// Stop on misspelled names, which would otherwise be silently ignored
#let checkNames(given, allowed, label) = {
  for name in given.keys() {
    assert(name in allowed, message: "Unknown " + label + ": " + name)
  }
}

// Fill in every setting the file didn't define
#let loadSettings(overrides) = {
  checkNames(overrides, defaultSettings, "setting")
  let config = defaultSettings + overrides
  checkNames(config.lang, defaultLangSettings, "part of speech in lang")
  checkNames(config.colors, defaultTextColors, "name in colors")
  assert(config.data != none, message: "The settings file needs to define data")
  // These two merge entry by entry instead of being replaced
  config.lang = defaultLangSettings + config.lang
  config.colors = defaultTextColors + config.colors
  config
}

/* ============================================================
   Data Loading
   ============================================================ */
// Trim cells of any whitespace
#let trimCells(rows) = rows.map(row => row.map(cell => cell.trim()))

// Use the settings file's rows, or load the shared file
#let loadTable(rows, defaultPath) = trimCells(
  if rows == auto { csv(defaultPath, delimiter: "\t") } else { rows }
)

// Turn a range string into a (start, end) pair of sortable verse numbers
#let parseRange(range) = {
  let clean = range.replace(regex("\\s"), "").replace("–", "-")
  let found = clean.match(regex("^(\\d+)(:(\\d+))?(-(\\d+)(:(\\d+))?)?$"))
  assert(found != none, message: "Could not read verseRange \"" + range + "\". Try something like \"2\", \"2-3\", or \"2:18-3:6\"")

  let (ch1, _, v1, dash, num2, _, v2) = found.captures
  let key(ch, v) = int(ch) * 1000 + int(v)

  let start = key(ch1, if v1 == none { 0 } else { v1 })
  let end = if dash == none {
    // Single chapter or single verse
    key(ch1, if v1 == none { 999 } else { v1 })
  } else if v2 != none {
    key(num2, v2)
  } else if v1 != none {
    // "2:1-17": the last number is a verse in the same chapter
    key(ch1, num2)
  } else {
    // "2-3": the last number is a chapter
    key(num2, 999)
  }
  assert(start <= end, message: "verseRange \"" + range + "\" ends before it starts")
  (start, end)
}

// Keep the header row plus every row that falls inside the range
#let filterByRange(rows, range) = {
  // If the range is empty, return all rows unfiltered
  if range.trim() == "" { return rows }

  let (start, end) = parseRange(range)
  let current = 0
  let kept = (rows.first(),)

  for row in rows.slice(1) {
    // Only the first word of a verse has a verse id, so remember the last one seen
    let ref = row.at(verseid).match(regex("(\\d+):(\\d+)$"))
    if ref != none {
      current = int(ref.captures.at(0)) * 1000 + int(ref.captures.at(1))
    }
    if current >= start and current <= end {
      kept.push(row)
    }
  }

  assert(kept.len() > 1, message: "No verses found for verseRange \"" + range + "\"")
  kept
}

// Turn a text row into a named record
#let toWord(row) = (
  english: row.at(engCol),
  greek: row.at(greCol),
  speech: row.at(speechCol),
  case: row.at(caseCol),
  aspectTense: row.at(aspectTenseCol),
  mood: row.at(moodCol),
  punc: row.at(engPuncCol),
  verse: row.at(verseid),
  strongs: row.at(strongid),
  begQuote: row.at(begQuoteCol),
)

#let toVocab(row) = (
  strongs: row.at(vocabStrCol),
  word: row.at(vocabWordCol),
  gloss: row.at(vocabGlossCol),
  included: row.at(vocabIncludeCol),
)

// Every word in the chosen verses (slice drops the header row)
#let loadWords(config) = {
  let rows = filterByRange(trimCells(config.data), config.verseRange)
  rows.slice(1).map(toWord)
}

// Vocabulary entries, minus the ones switched off in the file
#let loadVocab(config) = {
  if not config.vocabInclude { return () }
  let rows = loadTable(config.vocab, defaultVocabPath)
  rows.slice(1).map(toVocab).filter(entry => entry.included != "false")
}

/* ============================================================
   Word Processing
   ============================================================ */
// Level 1: simplified help words
#let simpleHelp(speech) = {
  if speech in pronouns { "Pronoun" }
  else if speech in particles { "Particle" }
  else { speech }
}

// Level 2: verbs split into finite, infinitive, and participle
#let categoryHelp(speech, mood) = {
  if speech != "Verb" { speech }
  else if mood in ("Participle", "Infinitive") { mood }
  else { "Finite Verb" }
}

// Level 3: verbs split by mood
#let moodHelp(speech, mood) = if speech == "Verb" { mood } else { speech }

#let helpWord(speech, mood, level) = {
  if level == 1 { simpleHelp(speech) }
  else if level == 2 { categoryHelp(speech, mood) }
  else if level == 3 { moodHelp(speech, mood) }
  else { "" }
}

// Decide how one word appears. Adds these fields to the word:
//   shown       the text to print
//   isEnglish   underline it
//   help        the small word underneath
//   vocabEntry  its vocabulary list entry, or none
//   needsGloss  Greek because of the lang settings, so look it up in the lexicon
#let resolveWord(word, config, vocab) = {
  let result = word + (
    shown: word.english, isEnglish: true, help: "", vocabEntry: none, needsGloss: false,
  )
  if word.speech == "" { return result }

  let (language, level) = config.lang.at(word.speech)
  let entry = vocab.find(e => e.strongs == word.strongs)
  result.help = helpWord(word.speech, word.mood, level)
  result.vocabEntry = entry

  if language == "Greek" or entry != none {
    result.shown = word.greek
    result.isEnglish = false
    result.needsGloss = entry == none
  }
  result
}

// Resolve every word, skipping empty rows
#let resolveWords(words, config, vocab) = {
  words
    .filter(word => word.english != "")
    .map(word => resolveWord(word, config, vocab))
}

/* ============================================================
   Statistics
   ============================================================ */
// Vocabulary list entries that appear in the text
#let usedVocab(resolved) = {
  resolved
    .map(word => word.vocabEntry)
    .filter(entry => entry != none)
    .dedup(key: entry => entry.strongs)
    .sorted(key: entry => entry.strongs)
}

// Strong's numbers of the other words shown in Greek
#let extraStrongs(resolved) = {
  resolved
    .filter(word => word.needsGloss)
    .map(word => word.strongs)
    .dedup()
    .sorted()
}

#let percentGreek(resolved) = {
  let greekCount = resolved.filter(word => word.shown == word.greek).len()
  calc.round(greekCount / resolved.len() * 100, digits: 1)
}

/* ============================================================
   Page Setup
   ============================================================ */
#let pageSetup(config, body) = {
  set document(author: config.author, title: config.documentTitle)
  set page(
    paper: config.paper,
    numbering: "1 of 1",
    margin: (top: 3em, left: 3.5em, right: 2.5em, bottom: 3em),
    header: context {
      if counter(page).get().first() > 1 { align(left, strong(config.title)) }
    },
  )
  show heading: set align(center)
  show heading.where(level: 3): set align(left)
  set text(size: config.fontSize, font: config.fonts)
  body
}

/* ============================================================
   Opening Chart
   ============================================================ */
// One row: part of speech, language, help level, and whether it occurs
#let chartRow((label, speech), lang, present) = (
  [#label],
  [#lang.at(speech).at(0)],
  [#lang.at(speech).at(1)],
  if speech in present [Yes] else [No],
)

// A heading, the column names, and one row per part of speech
#let chartSection(heading, parts, lang, present, helpLabel: "Help Level") = (
  grid.cell(colspan: 4, heading),
  [*Part of Speech*], [*Language*], strong(helpLabel), [*In Text*],
  ..parts.map(part => chartRow(part, lang, present)).flatten(),
)

#let chartGrid(cells, rows: (1.4em,)) = grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center,
  stroke: rgb(10, 10, 10),
  rows: rows,
  inset: 0.4em,
  ..cells,
)

#let helperChart(lang, present) = chartGrid(chartSection(
  [*Helper Family* (Uninflected)],
  (
    ("Adverbs", "Adverb"),
    ("Conjunctions", "Conjunction"),
    ("Particle", "Particle"),
    ("Prepositions", "Preposition"),
    ("Interjections", "Interjection"),
    ("Interrogative Particle", "Interrogative Particle"),
  ),
  lang, present,
))

#let nounChart(lang, present) = chartGrid(rows: (), {
  chartSection(
    [*Noun Family* (Case, Gender, Number Based)],
    (
      ("Article", "Article"),
      ("Adjectives", "Adjective"),
      ("Demonstrative Pronouns", "Demonstrative Pronoun"),
      ("Interrogative/Indefinite Pronouns", "Interrogative/Indefinite Pronoun"),
      ("Nouns", "Noun"),
      ("Reciprocal Pronouns", "Reciprocal Pronoun"),
      ("Relative Pronouns", "Relative Pronoun"),
    ),
    lang, present,
  )
  chartSection(
    [*Noun Family* (Case, Gender, Number, Person Based)],
    (
      ("Personal Pronouns", "Personal Pronoun"),
      ("Reflexive Pronouns", "Reflexive Pronoun"),
    ),
    lang, present,
  )
})

#let verbChart(lang, present) = chartGrid({
  chartSection(
    [*Verb Family* (Aspect/Tense Based + Finite Verbs are Mood Based)],
    (("Verbs", "Verb"),),
    lang, present,
  )
  chartSection(
    [*Miscellaneous*],
    (("Hebrew Word", "Hebrew Word"), ("Indeclinable", "Indeclinable")),
    lang, present,
    helpLabel: "Help",
  )
})

#let layerChart(lang, present) = text(size: 0.8em, {
  [ ]
  helperChart(lang, present)
  [ ]
  v(0em)
  [ ]
  nounChart(lang, present)
  [ ]
  v(0em)
  [ ]
  verbChart(lang, present)
  [ ]
})

/* ============================================================
   Front Page
   ============================================================ */
#let colorLegend(label, names, colors) = {
  [#label: ]
  names.map(name => text(size: 0.9em, fill: colors.at(name), name)).join([ ])
}

#let legends(config) = [
  #if config.caseColor [
    #colorLegend("Case Color Legend", ("Nominative", "Accusative", "Genitive", "Dative", "Vocative"), config.colors) \
  ]

  #if config.aspectTenseColor [
    #colorLegend("Aspect Legend", ("Present", "Imperfect", "Future", "Aorist", "Perfect", "Pluperfect"), config.colors) \
  ]
]

// Running count of Greek vocabulary and share of the text in Greek
#let summary(resolved) = {
  let count = usedVocab(resolved).len() + extraStrongs(resolved).len()
  if count > 0 [
    Vocab Count: #count #h(1em) Percentage in Greek: #percentGreek(resolved)%

  ]
}

#let frontPage(config, words, resolved) = [
  #v(-1em)
  #align(center)[#text(size: 2em, strong(config.title))]
  #v(-1em)
  #layerChart(config.lang, words.map(word => word.speech))
  #v(0em)
  #legends(config)

  #summary(resolved)
  #pagebreak()
]

/* ============================================================
   Glossary
   ============================================================ */
#let glossEntry(word, gloss) = [
  #text(size: 0.9em, weight: "bold", word)
  \-
  #text(size: 0.9em, weight: "regular", gloss)
]

#let glossGrid(label, entries) = [
  #emph(label)
  #v(-0.5em)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 0.6em, ..entries)
]

// Words from the vocabulary list
#let vocabGlossary(entries) = {
  if entries.len() == 0 { return }
  glossGrid(
    "Words from Vocabulary List:",
    entries.map(entry => glossEntry(entry.word, entry.gloss)),
  )
}

// Other Greek words, looked up in the lexicon
#let lexiconGlossary(strongsList, lexiconRows) = {
  if strongsList.len() == 0 { return }
  let lexicon = loadTable(lexiconRows, defaultLexiconPath)
  let found = strongsList.map(number => lexicon.find(row => row.at(strongsLex) == number))
  let missing = strongsList.filter(number => lexicon.all(row => row.at(strongsLex) != number))

  glossGrid(
    "Words from Parts of Speech Settings:",
    found.filter(row => row != none).map(row => glossEntry(row.at(greekLex), row.at(glossLex))),
  )
  if missing.len() > 0 [
    Words not found in lexicon: #missing
  ]
}

#let glossary(config, resolved) = {
  if not config.addGlossary { return }
  align(center, text(size: 1.5em, weight: "bold", "Glossary"))
  v(-1em)
  parbreak()
  vocabGlossary(usedVocab(resolved))
  parbreak()
  lexiconGlossary(extraStrongs(resolved), config.lexicon)
  pagebreak()
}

/* ============================================================
   Reading Text
   ============================================================ */
#let wordColor(word, config) = {
  if word.case != "" and config.caseColor { config.colors.at(word.case) }
  else if word.aspectTense != "" and config.aspectTenseColor { config.colors.at(word.aspectTense) }
  else { config.colors.regular }
}

// The main word stacked on top of its help word
#let wordBox(word, tint) = {
  let main = [#word.begQuote#word.shown#word.punc]
  // Underlining keeps English words from one Greek word visually together
  if word.isEnglish { main = underline(main) }

  box(inset: (bottom: 0.2em), align(center, stack(
    dir: ttb,
    spacing: 0.4em,
    text(fill: tint, main),
    text(size: 0.7em, emph(word.help)),
  )))
}

// Chapter and verse number, without the book name
#let verseMarker(verse) = {
  if verse == "" { return }
  let number = verse.find(regex("\\d+:\\d+$"))
  if number == none { return }
  v(0.5em)
  text(baseline: -1em, strong(number))
  h(1em)
}

// Extra space after the end of a sentence
#let sentenceGap(punc) = if punc.contains(regex("[;;.!?—]")) { h(0.3em) }

#let renderWord(word, config) = {
  verseMarker(word.verse)
  wordBox(word, wordColor(word, config))
  h(0.5em)
  sentenceGap(word.punc)
}

#let readingText(config, resolved) = resolved.map(word => renderWord(word, config)).join()

/* ============================================================
   Build the Reader
   ============================================================ */
#let config = loadSettings(dictionary(settings))
#let words = loadWords(config)
#let resolved = resolveWords(words, config, loadVocab(config))

#show: pageSetup.with(config)

#frontPage(config, words, resolved)
#glossary(config, resolved)
#readingText(config, resolved)