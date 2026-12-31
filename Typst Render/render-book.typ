//TODO: figure out greek puncuation
//TODO: figure out verb stuff
//TODO: sepatate settings files 

/* ===== Variables ===== */
/* ----- Reader Settings ----- */
#import "all-settings.typ" as settings

#settings.author
\
#settings.documentTitle 
\
#settings.paper
\
#settings.fontSize
\
#settings.fonts 
\
#settings.lang
\
#settings.colors
\
#settings.verseRange
\
#settings.caseColor
\
#settings.aspectTenseColor 
\
#settings.vocabInclude
\
#settings.addGlossary
#let author = "Brenden Harrell"
#let metaTitle = "Revelation-A-LowStatic"   // PDF metadata, not the cover title
#let paper = "us-letter"
#let fontSize = 16pt
#let fonts = ("Gentium Book Plus", "Noto Serif", "Noto Sans", "PT Serif")  // first available wins

//#let title = "1 John"
//#let data = load("1_John_Morph.tsv")
#let title = settings.title

/* Chapter/verse range to load into the reader. Leave as "" to load the whole book
//   "2"          all of chapter 2
//   "2-3"        chapters 2 through 3
//   "2:5"        a single verse
//   "2:1-17"     verses within one chapter
//   "2:18-3:6"   across chapters*/
#let verseRange = ""

// Turn Word colors on or off
#let caseColor = true 
#let aspectTenseColor = true 

// Include custom Vocab or not
#let vocabInclude = true

// Include Glossary or not
#let addGlossary = true

/* Toggle parts of speech "Greek" or "English"
  Toggle help level by number
  0. help word turned off
  1. simplified help words. All types of Pronouns, Particles, and Verbs grouped together.
  2. detailed base category help words. Pronouns and Particle split into full base categories. Verbs split into three main types.
  3. detailed mood help words. Verbs split into full mood categories.*/

#let langSettings = (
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

/* ----- Data Loading Settings ----- */
// Use to check header titles: Access row 0, column 1 
//#data.at(0).at(28)
//#vocab.at(0).at(6)
//#lexicon.at(0).at(6)

#let dataPath = settings.dataPath
#let vocabPath = settings.vocabPath
#let lexiconPath = settings.lexiconPath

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

/* ===== Constants ===== */
// Colors to help identify a word's case (nouns) or aspect (verbs)
#let text_colors = (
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
/* ===== End Variables and Constants ===== */

/* ===== Data Loading ===== */
// Load and process Translation Table, Vocab List, and Lexicon
// Trim cells of any whitespace as we load them
#let load(path) = csv(path, delimiter: "\t")  .map(row => row.map(cell => cell.trim()))

/* ----- Translation Table Loading ----- */
#let data = load(dataPath)

// Collect all the data we need from the Translation Table TSV file
// Slice will take off the header. At() will chose the column
// Start with the Translation Table
#let engWords = data.slice(1).map(row => row.at(engCol))
#let greWords = data.slice(1).map(row => row.at(greCol))
#let speech = data.slice(1).map(row=> row.at(speechCol))
#let case = data.slice(1).map(row=> row.at(caseCol))
#let punc = data.slice(1).map(row=> row.at(engPuncCol)) 
#let verse = data.slice(1).map(row=> row.at(verseid)) 
#let strongs = data.slice(1).map(row=> row.at(strongid)) 
#let aspectTense = data.slice(1).map(row=> row.at(aspectTenseCol)) 
#let mood = data.slice(1).map(row=> row.at(moodCol)) 
#let begQuote = data.slice(1).map(row=> row.at(begQuoteCol)) 

// Pair English text, Greek text, Part of speech, Case, aspect/tense, mood, English Puncuation, verse id, strongs id, and opening quote columns
#let wordPair = engWords.zip(greWords, speech, case, aspectTense, mood, punc, verse, strongs, begQuote)

// Turn a verserange string into a (start, end) pair of sortable verse numbers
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

// Keep the header row plus every row that falls inside the verse range
#let filterByRange(rows, range) = {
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

// Filter the Translation Table to only include the verses in the specified range
#let data = filterByRange(data, verseRange)

/* ----- Vocab List and Lexicon Loading ----- */
// Load Lexicon from table
#let lexicon = load(lexiconPath)
// Load Vocab from table
#let vocab = load(vocabPath)

// Load list of vocab words that can be toggled individually according to the TSV file
#let vocabList = vocab.slice(1).map(row=> row.at(vocabStrCol))
#let vocabWord = vocab.slice(1).map(row=> row.at(vocabWordCol))
#let vocabGloss = vocab.slice(1).map(row=> row.at(vocabGlossCol))
#let vocabIncYesNo = vocab.slice(1).map(row=> row.at(vocabIncludeCol))

// Pair the strongs code, word, gloss, and the include value
#let vocabPair = vocabList.zip(vocabWord, vocabGloss, vocabIncYesNo)
// Filter out words marked as false
#let filteredVocab = vocabPair.filter(((num, word, def, label)) => label != "false")
/* ===== End Data Loading ===== */

/* ===== Inital Page Setup ===== */
#set document(author: author, title: metaTitle)
#set page(paper: paper, numbering:"1 of 1",
margin: (top:3em, left:3.5em, right:2.5em, bottom: 3em),
  header: context {
    if counter(page).get().first() > 1 [ #align(left, strong(title))]}
) 
#show heading: set align(center)
#show heading.where(level: 3): set align(left)
// Fonts
#set text(size: fontSize, font: fonts)
/* ===== End Page Setup ===== */

/* ===== Process Reader ===== */
// format pairs of words staking main word on top of help word
#let text_pair(word, case, aspectTense, punc, under, help, verse, begQuote) = {
  let tint
  if case != "" and caseColor == true {
    tint = text_colors.at(case)
  } else if aspectTense != "" and aspectTenseColor == true {
    tint = text_colors.at(aspectTense)
  } else {
    tint = text_colors.at("regular") 
  }
   
  let styledWord 
  let helpWord = ""

  // Check if word is english and underline if it is so that all english words that come from a single greek word stay together visually
  if under == true {
    styledWord = underline[#begQuote#word#punc]
  } else {
    styledWord = [#begQuote#word#punc]
  }

  // Check if we should display help word
  if help != "" {
    helpWord = help
  }

  box(stroke: none, inset: (right:0em,left:0em, bottom:0.2em))[
    #align(center)[#stack(
      dir: ttb,
      spacing: 0.4em,
      text(fill: tint, styledWord),
      text(size: 0.7em, emph[#helpWord]),)]]
  h(0.5em)
}

// Display as paragraphs and space for commas and periods
#let lines = () 
// filter out all empty rows 
#let wordCount = wordPair.filter(w => w.at(0) != "" and w.at(0) != " ").len()
#let unTranslatedCount = 0
#let vocabInText = ()
#let extraVocab = ()

#for (engWord, greWord, speech, case, aspectTense, mood, punc, verse, strongs, begQuote) in wordPair {
  let word = engWord
  let under = true
  let help = ""
  let id = ""

  //Don't print anything for empty row
  if word == "" or word == " "{
    continue
  } 
  
  // Check to see if we have a verse id at this word or not
  if verse != "" {
    // If we do we will start with and Verse Number
    // Take of the book name and keep the chapter and verse number
    id = verse.find(regex("\\d+:\\d+$"))
  }

  // Check if Part of Speech is defined
  if speech != ""{
    // If it is we display the help word by level
    if langSettings.at(speech).at(1) == 0 {
      //Empty Help Word for level 0
      help = ""
    } else if langSettings.at(speech).at(1) == 1 {
      // Simplified help words for level 1
      if speech == "Demonstrative Pronoun" or speech == "Interrogative/Indefinite Pronoun" or speech == "Reciprocal Pronoun" or speech == "Relative Pronoun" or speech == "Personal Pronoun" or speech == "Reflexive Pronoun"{
        help = "Pronoun"
      } else if speech == "Particle" or speech == "Interrogative Particle" { 
        help = "Particle"
      } else {
        help = speech
      }
    } else if langSettings.at(speech).at(1) == 2 {
      // introduce the main categories of verbs for level 2
      if speech == "Verb"{
        if mood == "Participle"{
          help = mood
        } else if mood == "Infinitive"{
         help = mood
       } else {
         help = "Finite Verb"
       }
      } else {
        // Detailed part of speech categories for all other parts on level 2
        help = speech
      }
    } else if langSettings.at(speech).at(1) == 3 {
       // Detailed mood categories of verbs for level 3
      if speech == "Verb"{
        help = mood
      } else {
        // No difference from level 2 for all other parts than verbs
        help = speech
      }
    }

    
    // Check if word is on our vocabulary list and if we are including vocabulary
    let onList = vocabInclude and filteredVocab.any(((num, word, def, label)) => num == strongs)
    
    // Check if we are using the greek word for this part of speech.
    let inGreek = langSettings.at(speech).at(0) == "Greek"

    // If we are using the greek do not underline it and set the greek word
    if inGreek or onList {
      word = greWord
      under = false

      // Keep count of which greek words have been seen in the text
      if onList {
        if vocabInText.all(r => r.at(0) != strongs) {
          vocabInText.push(filteredVocab.find(r => r.at(0) == strongs))
        }
      } else if strongs not in extraVocab {
        extraVocab.push(strongs)
      }
    }
  }

  if word == greWord {
    unTranslatedCount = unTranslatedCount + 1
  }

  if id != "" {
    lines.push([#v(0.5em)])
    lines.push([#text(baseline: -1em)[*#id*]])
    lines.push([#h(1em)])
  }
  
  lines.push(text_pair(word, case, aspectTense, punc, under, help, id, begQuote))
  
  if punc.contains(regex("[;;.!?—]")) {
    lines.push([#h(0.3em)])
  }
}

/* ===== Render Opening Chart and Legends ===== */
// Table to display how each part of speech is rendered in the following reader
#let layer_chart(settings) = {
// Show what layer is which language and if help word is displayed   
text(size: 0.8em,
  [#grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (1.4em),
    inset: 0.4em,
    grid.cell(colspan: 4, [*Helper Family* (Uninflected)]),
    grid.cell([*Part of Speech*]  ),
    grid.cell([*Language*]),
    grid.cell([*Help Level*]),
    grid.cell([*In Text*]),
    
        grid.cell([Adverbs]),
    grid.cell(langSettings.at("Adverb").at(0)),
    grid.cell([#langSettings.at("Adverb").at(1)]),
    grid.cell(if speech.contains("Adverb"){"Yes"} else {"No"}),
    
      grid.cell([Conjunctions]),
    grid.cell(langSettings.at("Conjunction").at(0)),
    grid.cell([#langSettings.at("Conjunction").at(1)]),
    grid.cell(if speech.contains("Conjunction"){"Yes"} else {"No"}),
    
          grid.cell([Particle]),
    grid.cell(langSettings.at("Particle").at(0)),
    grid.cell([#langSettings.at("Particle").at(1)]),
    grid.cell(if speech.contains("Particle"){"Yes"} else {"No"}),
        
          grid.cell([Prepositions]),
    grid.cell(langSettings.at("Preposition").at(0)),
    grid.cell([#langSettings.at("Preposition").at(1)]),
    grid.cell(if speech.contains("Preposition"){"Yes"} else {"No"}),
    
      grid.cell([Interjections]),
    grid.cell(langSettings.at("Interjection").at(0)),
    grid.cell([#langSettings.at("Interjection").at(1)]),
    grid.cell(if speech.contains("Interjection"){"Yes"} else {"No"}),
  
        grid.cell([Interrogative Particle]),
    grid.cell(langSettings.at("Interrogative Particle").at(0)),
    grid.cell([#langSettings.at("Interrogative Particle").at(1)]),
    grid.cell(if speech.contains("Interrogative Particle"){"Yes"} else {"No"}),
  )
  #v(0em)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (),
    inset: 0.4em,
    grid.cell(colspan: 4, [*Noun Family* (Case, Gender, Number Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help Level*]),
    grid.cell([*In Text*]),
    
      grid.cell([Article]),
    grid.cell(langSettings.at("Article").at(0)),
    grid.cell([#langSettings.at("Article").at(1)]),
    grid.cell(if speech.contains("Article"){"Yes"} else {"No"}),
    
      grid.cell([Adjectives]),
    grid.cell(langSettings.at("Adjective").at(0)),
    grid.cell([#langSettings.at("Adjective").at(1)]),
    grid.cell(if speech.contains("Adjective"){"Yes"} else {"No"}),
    
      grid.cell([Demonstrative Pronouns]),
    grid.cell(langSettings.at("Demonstrative Pronoun").at(0)),
    grid.cell([#langSettings.at("Demonstrative Pronoun").at(1)]),
    grid.cell(if speech.contains("Demonstrative Pronoun"){"Yes"} else {"No"}),
    
      grid.cell([Interrogative/Indefinite Pronouns]),
    grid.cell(langSettings.at("Interrogative/Indefinite Pronoun").at(0)),
    grid.cell([#langSettings.at("Interrogative/Indefinite Pronoun").at(1)]),  
    grid.cell(if speech.contains("Interrogative/Indefinite Pronoun"){"Yes"} else {"No"}),

      grid.cell([Nouns]),
    grid.cell(langSettings.at("Noun").at(0)),
    grid.cell([#langSettings.at("Noun").at(1)]),
    grid.cell(if speech.contains("Noun"){"Yes"} else {"No"}),
      
        grid.cell([Reciprocal Pronouns]),
    grid.cell(langSettings.at("Reciprocal Pronoun").at(0)),
    grid.cell([#langSettings.at("Reciprocal Pronoun").at(1)]),
    grid.cell(if speech.contains("Reciprocal Pronoun"){"Yes"} else {"No"}),
    
      grid.cell([Relative Pronouns]),
    grid.cell(langSettings.at("Relative Pronoun").at(0)),
    grid.cell([#langSettings.at("Relative Pronoun").at(1)]),
    grid.cell(if speech.contains("Relative Pronoun"){"Yes"} else {"No"}),
    
    grid.cell(colspan: 4, [*Noun Family* (Case, Gender, Number, Person Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help Level*]),
    grid.cell([*In Text*]),
    
      grid.cell([Personal Pronouns]),
    grid.cell(langSettings.at("Personal Pronoun").at(0)),
    grid.cell([#langSettings.at("Personal Pronoun").at(1)]),
    grid.cell(if speech.contains("Personal Pronoun"){"Yes"} else {"No"}),

      grid.cell([Reflexive Pronouns]),
    grid.cell(langSettings.at("Reflexive Pronoun").at(0)),
    grid.cell([#langSettings.at("Reflexive Pronoun").at(1)]),
    grid.cell(if speech.contains("Reflexive Pronoun"){"Yes"} else {"No"}),
  )
  #v(0em)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (1.4em),
    inset: 0.4em,
    grid.cell(colspan: 4, [*Verb Family* (Aspect/Tense Based + Finite Verbs are Mood Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help Level*]),
    grid.cell([*In Text*]),
    
        grid.cell([Verbs]),
    grid.cell(langSettings.at("Verb").at(0)),
    grid.cell([#langSettings.at("Verb").at(1)]),
    grid.cell(if speech.contains("Verb"){"Yes"} else {"No"}),

    grid.cell(colspan: 4, [*Miscellaneous*]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    grid.cell([*In Text*]),
    
      grid.cell([Hebrew Word]),
    grid.cell(langSettings.at("Hebrew Word").at(0)),
    grid.cell([#langSettings.at("Hebrew Word").at(1)]), 
    grid.cell(if speech.contains("Hebrew Word"){"Yes"} else {"No"}),
        
      grid.cell([Indeclinable]),
    grid.cell(langSettings.at("Indeclinable").at(0)),
    grid.cell([#langSettings.at("Indeclinable").at(1)]),
    grid.cell(if speech.contains("Indeclinable"){"Yes"} else {"No"}),
    )
  ])
}

// Define Case Color Legend
#let caseColorLegend = [
  Case Color Legend: 
  #text(size:0.9em, fill:text_colors.at("Nominative"))[Nominative] 
  #text(size:0.9em, fill:text_colors.at("Accusative"))[Accusative] 
  #text(size:0.9em, fill:text_colors.at("Genitive"))[Genitive] 
  #text(size:0.9em, fill:text_colors.at("Dative"))[Dative] 
  #text(size:0.9em, fill:text_colors.at("Vocative"))[Vocative]
]

// Define Aspect/Tense Color Legend
#let aspectColorLegend = [
  Aspect Legend: 
  #text(size:0.9em, fill:text_colors.at("Present"))[Present]
  #text(size:0.9em, fill:text_colors.at("Imperfect"))[Imperfect]
  #text(size:0.9em, fill:text_colors.at("Future"))[Future] 
  #text(size:0.9em, 
  fill:text_colors.at("Aorist"))[Aorist] 
  #text(size:0.9em, fill:text_colors.at("Perfect"))[Perfect] 
  #text(size:0.9em, fill:text_colors.at("Pluperfect"))[Pluperfect] 
]

// Render Front Page
#v(-1em)
#align(center)[#text(size:2em, strong(title))]
#v(-1em)
#layer_chart(langSettings)
#v(0em)
// Render Case Color Legend
#if caseColor == true [
  #caseColorLegend \
]

// Render Aspect/Tense Color Legend
#if aspectTenseColor == true [
  #aspectColorLegend \
]

// Render Vocab Count and Percentage of Greek in Text
#if extraVocab.len() > 0 or vocabInText.len() > 0 [
  // Running count of Greek vocabulary included
  Vocab Count: 
  #(extraVocab.len() + vocabInText.len()) 
  #h(1em) 
  // Total percentage of text in Greek
  Percentage in Greek: #calc.round((unTranslatedCount / wordCount) * 100, digits: 1)%

]
#pagebreak()
/* ===== End Chart and Legends ===== */

/* ===== Render Glossary ===== */
// Render Glossary Title
#if addGlossary [
  #align(center)[#text(size:1.5em, weight:"bold", "Glossary")]
  #v(-1em)
]
// Render Vocabulary Glossary
#if addGlossary and vocabInText.len() > 0 [
  #let vocabSort = vocabInText.sorted()
  _Words from Vocabulary List:_
  #v(-0.5em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 0.6em,
    //stroke: black,
    ..vocabSort.map(entry => [
      #text(size: 0.9em, weight: "bold", entry.at(1))
      \-
      #text(size: 0.9em, weight: "regular", entry.at(2))
  ]))
]
// Render Extra Words Glossary
#if addGlossary and extraVocab.len() > 0 [
  #let extraLexRows = ()
  #let extraVocabSort = extraVocab.sorted()
  #let missing = ()
  #for strong in extraVocabSort {
    let row = lexicon.find(r => r.at(strongsLex) == strong)
    if row == none { missing.push(strong) } else { extraLexRows.push(row) }
  }
  _Words from Parts of Speech Settings:_
  #v(-0.5em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 0.6em,
    //stroke: black,
    ..extraLexRows.map(entry => [
      #text(size: 0.9em, weight: "bold",entry.at(greekLex))
      \-
      #text(size: 0.9em, weight: "regular",entry.at(glossLex))
  ]))
  #if missing != () [
    Words not found in lexicon: #missing 
  ]
]
// Render Glossary Page Break
#if addGlossary [
#pagebreak()
]
/* ===== End Glossary ===== */

/* ===== Render Reader ===== */
// The rest of the pages rendered by paragraph
#lines.join()
/* ===== End Render Reader ===== */