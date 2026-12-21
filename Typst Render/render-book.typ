#set document(author: "Brenden Harrell", title: "Low-Static Greek Reader")

#let title = "1 John"
#let verseslice = 7

#set page(paper: "us-letter", numbering: (..nums) => 
  box(inset: -0.1em, text(size: 1em, baseline: -0.09em, sym.maltese)) 
  + " "  
  + nums.pos().map(str).join(" of ") 
  + " " 
  + box(inset: -0.1em, text(size: 1em, baseline: -0.09em, sym.maltese)),
margin: (top:3em, left:3.5em, right:2.5em, bottom: 3em),
  header: context {
    if counter(page).get().first() > 1 [ #align(center,title)]}
)
  
#show heading: set align(center)
#show heading.where(level: 3): set align(left)

// Local fonts
//#set text(size: 16pt, font: ("gentium", "arial"))
// Typst app fonts
#set text(size: 16pt, font: ("Noto Serif","Noto Sans", "PT Serif"))

//#let data = csv("1_John_Morph.tsv", delimiter: "\t")
//#let vocab = csv("brenden_gre_words.tsv", delimiter: "\t")

#let data = csv("../bsb_resources/1_John_Morph.tsv", delimiter: "\t")
#let vocab = csv("../TBESG_Resources/brenden_gre_words.tsv", delimiter: "\t")

//TODO: add vocab toggle option from TSV
// add aspect colors
// use flexoki color palett
//TODO: split out Help levels so that an individual part of speech gets more specific and harder going down the levels. Verb -> Main Verb Types -> Mood/Infinative/Participal  
//TODO: Add in display for infinitives and participals and finite verbs (mood based)
//TODO: figure out specific vocab add in
//TODO: build simple vocab table with greek word, and lexicon code. use the code to know if we should display it or not
//TODO: figure out greek puncuation
//TODO: figure out verb stuff
//TODO: figure auto gen glossary for vocab lists
/*
- make a basic list using lexicon and 1john 50 
- load and filter in words from list 
- regularize Greek ids in bsb table 
- start cleaning script for bsb table to do it 
3. rebuild display logic to use regex so that things are as consistent as possible

Case Colors 
Orange nectarine 🍑 - nominative - orange #FF9030
Red apple 🍎 - accusative - red #FF4136
Green grass 🌱- genitive - dark green #3E9971
Dark Blue 🌊 - dative - dark blue #2D8CDF
Violet Purple 🪻 - vocative - light purple - #B925CE

Aspect Colors 
Yellow/golden - e8b904
Dark Brown - 74482a
Light brown/tan - a17e61
Light blue - 8bcef7
Dark Grey 
Pink 
Dark Purple - 540CB8
Dark green 
*/

// Use to check header titles: Access row 0, column 1 
//#data.at(0).at(28)
//#vocab.at(0).at(6)

// Data Columns Needed from TSV file
#let verseid = 10
#let strongid = 9
#let greCol = 4

#let engCol = 21
#let engPuncCol = 22

#let speechCol = 23
#let caseCol = 24
#let gendCol = 25
#let numCol = 26
#let persCol = 27
#let aspectTenseCol = 28
#let moodCol = 29
#let voiceCol = 30
#let degCol = 31 


// Vocab Columns needed from TSV file
#let vocabStrCol = 2
#let vocabIncludeCol = 6

#let caseColor = true 
#let aspectTenseColor = true 
#let vocabInclude = true

// Toggle parts of speech "Greek" or "English"
#let langSettings = (
  // Helper Family (Uninflected) Parts of Speech
  "Adverb": "English", // Adverb
  "Conjunction": "Greek", // Conjuction
  "Particle": "Greek", // Particle
  "Preposition": "Greek", // Preposition
  "Interjection": "English", // Interjection
  "Interrogative Particle": "English", // Interrogative Particle

  // Noun Family (Case, Gender, Number) Parts of Speech
  "Article": "Greek", // Article
  "Adjective": "English", // Adjective
  "Demonstrative Pronoun": "English", // Demonstrative Pronoun
  "Interrogative/Indefinite Pronoun": "English", // Interrogative/Indefinite Pronoun
  "Noun": "English", // Noun
  "Reciprocal Pronoun": "English", // Reciprocal Pronoun
  "Relative Pronoun": "English", // Relative Pronoun

  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
  "Personal Pronoun": "English", //Personal Pronoun
  "Reflexive Pronoun": "English", //Reflexive Pronoun

  // Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
        // Infinite Verb Family (Aspect, Voice) Parts of Speech
        // Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
  "Verb": "English",
  
  // Miscellaneous Parts of Speech    
  "Hebrew Word": "English", // Hebrew Word
  "Indeclinable": "English", // Indeclinable
)

// Toggle if help words are displayed or not
#let helpSettings = (
  // Helper Family (Uninflected) Parts of Speech
  "Adverb": true, // Adverb
  "Conjunction": false, // Conjuction
  "Particle": true, // Particle
  "Preposition": false, // Preposition
  "Interjection": true, // Interjection
  "Interrogative Particle": true, // Interrogative Particle

  // Noun Family (Case, Gender, Number) Parts of Speech
   "Article": false, // Article
  "Adjective": true, // Adjective
  "Demonstrative Pronoun": true, // Demonstrative Pronoun
  "Interrogative/Indefinite Pronoun": true, // Interrogative/Indefinite Pronoun
  "Noun": true, // Noun
  "Reciprocal Pronoun": true, // Reciprocal Pronoun
  "Relative Pronoun": true, // Relative Pronoun

  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
   "Personal Pronoun": true, //Personal Pronoun
  "Reflexive Pronoun": true, //Reflexive Pronoun

  // Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
        // Infinite Verb Family (Aspect, Voice) Parts of Speech
        // Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
   "Verb": true,
  
  // Miscellaneous Parts of Speech    
  "Hebrew Word": true, // Hebrew Word
  "Indeclinable": true, // Indeclinable
)

// Colors to help identify a word's case (nouns) or aspect (verbs)
#let text_colors = (
   "regular":rgb("100f0f"), // Regular Black - Flexoki black
   
  // Case Colors
  "Nominative":rgb("#ec8b49"), // Nominative - Orange - Flexoki orange-300 ec8b49
  "Accusative":rgb("#af3029"), // Accusative - Red - Flexoki red-600
  "Genitive": rgb("#3f8c68"), // Genintive - Green - custom color #3f8c68
  "Dative":rgb("#1a4f8c"), // Dative - Dark Blue - Flexoki blue-700
  "Vocative":rgb("#790f8a"), // Vocative - Purple - custom color #790f8a


  // Aspect/Tense Colors 
  "Present":rgb("#a02f6f"), // Present - Pink - Flexoki magenta-600
  "Imperfect":rgb("#2b78d1"), // Imperfect - Light Blue - custom light blue off flexoki blue-700
  "Future":rgb("#799c53"), // Future - Light Green 799c53
  "Aorist": rgb("#693501"),// Aorist - Brown custom color 693501
  "Perfect":rgb("#ad8301"), // Perfect - Gold - Flexoki yellow-600
  "Pluperfect":rgb("#61605c"), // Pluperfect - Silver - Flexoki base-600
  
)

// Printed legend on top of page
#let caseColorLegend = [
  Case Color Legend: 
  #text(size:0.9em, fill:text_colors.at("Nominative"))[Nominative] 
  #text(size:0.9em, fill:text_colors.at("Accusative"))[Accusative] 
  #text(size:0.9em, fill:text_colors.at("Genitive"))[Genitive] 
  #text(size:0.9em, fill:text_colors.at("Dative"))[Dative] 
  #text(size:0.9em, fill:text_colors.at("Vocative"))[Vocative]
]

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



// Tables to display how each part of speech is rendered in the following reader
#let layer_chart(settings) = {
// Show what layer is which language and if help word is displayed   
text(size: 0.8em,
  [#grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (1.4em),
    inset: 0.4em,
    grid.cell(colspan: 3, [*Helper Family* (Uninflected)]),
    grid.cell([*Part of Speech*]  ),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
        grid.cell([Adverbs]),
    grid.cell(langSettings.at("Adverb")), 
    grid.cell(if helpSettings.at("Adverb") [Yes] else [No]),
    
      grid.cell([Conjunctions]),
    grid.cell(langSettings.at("Conjunction")),
    grid.cell(if helpSettings.at("Conjunction") [Yes] else [No]),

          grid.cell([Particle]),
    grid.cell(langSettings.at("Particle")),
    grid.cell(if helpSettings.at("Particle") [Yes] else [No]),
          grid.cell([Prepositions]),
    grid.cell(langSettings.at("Preposition")),
    grid.cell(if helpSettings.at("Preposition") [Yes] else [No]),
    
      grid.cell([Interjections]),
    grid.cell(langSettings.at("Interjection")),
    grid.cell(if helpSettings.at("Interjection") [Yes] else [No]),
  
        grid.cell([Interrogative Particle]),
    grid.cell(langSettings.at("Interrogative Particle")),
    grid.cell(if helpSettings.at("Interrogative Particle") [Yes] else [No]),
  )
  #v(0em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (),
    inset: 0.4em,
    grid.cell(colspan: 3, [*Noun Family* (Case, Gender, Number Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
      grid.cell([Article]),
    grid.cell(langSettings.at("Article")),
    grid.cell(if helpSettings.at("Article") [Yes] else [No]),
    
      grid.cell([Adjectives]),
    grid.cell(langSettings.at("Adjective")),
    grid.cell(if helpSettings.at("Adjective") [Yes] else [No]),
    
      grid.cell([Demonstrative Pronouns]),
    grid.cell(langSettings.at("Demonstrative Pronoun")),
    grid.cell(if helpSettings.at("Demonstrative Pronoun") [Yes] else [No]),
    
      grid.cell([Interrogative/Indefinite Pronouns]),
    grid.cell(langSettings.at("Interrogative/Indefinite Pronoun")),
    grid.cell(if helpSettings.at("Interrogative/Indefinite Pronoun") [Yes] else [No]),  

      grid.cell([Nouns]),
    grid.cell(langSettings.at("Noun")),
    grid.cell(if helpSettings.at("Noun") [Yes] else [No]),
      
        grid.cell([Reciprocal Pronouns]),
    grid.cell(langSettings.at("Reciprocal Pronoun")),
    grid.cell(if helpSettings.at("Reciprocal Pronoun") [Yes] else [No]),
    
      grid.cell([Relative Pronouns]),
    grid.cell(langSettings.at("Relative Pronoun")),
    grid.cell(if helpSettings.at("Relative Pronoun") [Yes] else [No]),
    
    grid.cell(colspan: 3, [*Noun Family* (Case, Gender, Number, Person Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
      grid.cell([Personal Pronouns]),
    grid.cell(langSettings.at("Personal Pronoun")),
    grid.cell(if helpSettings.at("Personal Pronoun") [Yes] else [No]),

      grid.cell([Reflexive Pronouns]),
    grid.cell(langSettings.at("Reflexive Pronoun")),
    grid.cell(if helpSettings.at("Reflexive Pronoun") [Yes] else [No]),

  )
  #v(0em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (1.4em),
    inset: 0.4em,
    grid.cell(colspan: 3, [*Verb Family* (Aspect Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
        grid.cell([Verbs]),
    grid.cell(langSettings.at("Verb")),
    grid.cell(if helpSettings.at("Verb") [Yes] else [No]),
    // Decide how to handle Participles and Infinatives later

    grid.cell(colspan: 3, [*Miscellaneous*]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
      grid.cell([Hebrew Word]),
    grid.cell(langSettings.at("Hebrew Word")),
    grid.cell(if helpSettings.at("Hebrew Word") [Yes] else [No]), 
      grid.cell([Indeclinable]),
    grid.cell(langSettings.at("Indeclinable")),
    grid.cell(if helpSettings.at("Indeclinable") [Yes] else [No]),
    )
  ])
}

// format pairs of words staking main word on top of help word
#let text_pair(word, subword, case, aspectTense, punc, under, help, verse) = {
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
    styledWord = underline[#word#punc]
  } else {
    styledWord = [#word#punc]
  }

  // Check if we should display help word
  if help == true {
    helpWord = subword
  }

  box(stroke: none, inset: (right:0em,left:0em, bottom:0.2em))[
    #align(center)[#stack(
      dir: ttb,
      spacing: 0.4em,
      text(fill: tint, styledWord),
      text(size: 0.7em, emph[#helpWord]),)]]
  h(0.5em)
}

// Collect all the data we need from the TSV file
// Slice will take off the header. At() will chose the column
#let engWords = data.slice(1).map(row => row.at(engCol))
#let greWords = data.slice(1).map(row => row.at(greCol))
#let speech = data.slice(1).map(row=> row.at(speechCol))
#let case = data.slice(1).map(row=> row.at(caseCol))
#let punc = data.slice(1).map(row=> row.at(engPuncCol)) 
#let verse = data.slice(1).map(row=> row.at(verseid)) 
#let strongs = data.slice(1).map(row=> row.at(strongid)) 
#let aspectTense = data.slice(1).map(row=> row.at(aspectTenseCol)) 

// Pair English text, Greek text, Part of speech, Case, and English Puncuation columns
#let wordPair = engWords.zip(greWords, speech, case, aspectTense, punc, verse, strongs)

// Load list of vocab words that can be toggled individually according to the TSV file
#let vocabList = vocab.slice(1).map(row=> row.at(vocabStrCol))
#let vocabIncYesNo = vocab.slice(1).map(row=> row.at(vocabIncludeCol))

// Pair the strongs code and the include value
#let vocabPair = vocabList.zip(vocabIncYesNo)
#let filteredVocab = vocabPair.filter(((num, label)) => label != "false")




// Display as paragraphs and space for commas and periods
#let lines = () 
#let vocabCount = filteredVocab.len()
#let extraVocab = ()
#for (engWord, greWord, speech, case, aspectTense, punc, verse, strongs) in wordPair {
  let word = engWord
  let under = true
  let help = false
  let id = ""

  //Don't print anything for empty r
  if word == "" or word == " "{
    continue
  } 
  
  // Check to see if we have a verse id at this word or not
  if verse != "" {
    id = verse
  }

  // Check if Part of Speech is defined
  if speech != ""{
    // Check if we displaying the help word or not
    if helpSettings.at(speech) == true {
      help = true
    } 
    // Check if we are using the greek word for this part of speech. If so do not underline it
    if langSettings.at(speech) == "Greek"{
      word = greWord
      under = false
      // Count additional vocab that is not coming off of our vocabulary list
      if filteredVocab.any(item => item.contains(strongs)) != true and  extraVocab.contains(strongs) != true {
        vocabCount = vocabCount + 1
        extraVocab.push(strongs)
      }
    }  else if vocabInclude == true {
    // Check if we are including a vocab list override
    // if we are see if this word is on the list and override it to greek
    if filteredVocab.any(item => item.contains(strongs)) {
      word = greWord
      under = false
    }
  }
  }
  

  
  if id != "" {
    // Display the start of a verse 
    lines.push([#v(0.5em)])
    //lines.push([#v(0.5em)])
    lines.push([#text(baseline: -1em)[*#verse.slice(verseslice)*]])
    lines.push([#h(1em)])
    lines.push(text_pair(word, speech, case, aspectTense, punc, under, help, id))
  
  } else if punc.contains(".") or punc.contains("—"){
    //TODO: check to make sure these are all of the correct ending puctuations
    // Add new line at the end of a sentince
    lines.push(text_pair(word, speech, case, aspectTense, punc, under, help, id))
    lines.push([#v(0.25em)])
    
  } else {
    // Regular word spacing 
    lines.push(text_pair(word, speech, case, aspectTense, punc, under, help, id))
  }
} 

#align(center)[#text(size:2em, strong(sym.maltese + " " + sym.dash.wave + " " + title + " " + sym.dash.wave + " " + sym.maltese))]
#v(-1.5em)
#layer_chart(langSettings)
#v(0em)
#if caseColor == true [
  #caseColorLegend \
]
#if aspectTenseColor == true [
  #aspectColorLegend \
]
#if vocabList.len() > 0 and vocabInclude == true [
  Vocab Count: #vocabCount
]
#v(0.8em)
#pagebreak()

// Render the paragraphs
#lines.join()
