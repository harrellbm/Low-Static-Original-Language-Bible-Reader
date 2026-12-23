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
#set text(size: 16pt, font: ("Gentium Book Plus", "Arial"))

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
// Toggle help level by number
  // 0 help word turned off
  // 1 simplified help words. All types of Pronouns, Particles, and Verbs grouped together.
  // 2 detailed base category help words. Pronouns and Particle split into full base categories. Verbs split into three main types.
  // 3 detailed mood help words. Verbs split into full mood categories.

#let langSettings = (
  // Helper Family (Uninflected) Parts of Speech
  "Adverb": ("English", 1), // Adverb
  "Conjunction": ("Greek", 0), // Conjuction
  "Particle": ("Greek", 2), // Particle split from interrogative at level 2
  "Preposition": ("Greek", 0), // Preposition
  "Interjection": ("English", 1), // Interjection
  "Interrogative Particle": ("English", 1), // Interrogative Particle split from other particles at level 2

  // Noun Family (Case, Gender, Number) Parts of Speech
  "Article": ("Greek", 0), // Article
  "Adjective": ("English", 2), // Adjective
  "Demonstrative Pronoun": ("English", 2), // Demonstrative Pronoun split from other pronouns at level 2
  "Interrogative/Indefinite Pronoun": ("English", 2), // Interrogative/Indefinite Pronoun split from other pronouns at level 2
  "Noun": ("English", 1), // Noun
  "Reciprocal Pronoun": ("English", 2), // Reciprocal Pronoun split from other pronouns at level 2
  "Relative Pronoun": ("English", 2), // Relative Pronoun split from other pronouns at level 2

  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
  "Personal Pronoun": ("English", 2), //Personal Pronoun split from other pronouns at level 2
  "Reflexive Pronoun": ("English", 2), //Reflexive Pronoun split from other pronouns at level 2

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
#let mood = data.slice(1).map(row=> row.at(moodCol)) 

// Pair English text, Greek text, Part of speech, Case, and English Puncuation columns
#let wordPair = engWords.zip(greWords, speech, case, aspectTense, mood, punc, verse, strongs)

// Load list of vocab words that can be toggled individually according to the TSV file
#let vocabList = vocab.slice(1).map(row=> row.at(vocabStrCol))
#let vocabIncYesNo = vocab.slice(1).map(row=> row.at(vocabIncludeCol))

// Pair the strongs code and the include value
#let vocabPair = vocabList.zip(vocabIncYesNo)
#let filteredVocab = vocabPair.filter(((num, label)) => label != "false")



// Tables to display how each part of speech is rendered in the following reader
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

// format pairs of words staking main word on top of help word
#let text_pair(word, case, aspectTense, punc, under, help, verse) = {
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
#let vocabCount = filteredVocab.len()
#let extraVocab = ()
#for (engWord, greWord, speech, case, aspectTense, mood, punc, verse, strongs) in wordPair {
  let word = engWord
  let under = true
  let help = ""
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
    if langSettings.at(speech).at(1) == 0 {
      //Empty Help Word for setting 0
      help = ""
    } else if langSettings.at(speech).at(1) == 1 {
      // Simplified help words for setting 1
      if speech == "Demonstrative Pronoun" or speech == "Interrogative/Indefinite Pronoun" or speech == "Reciprocal Pronoun" or speech == "Relative Pronoun" or speech == "Personal Pronoun" or speech == "Reflexive Pronoun"{
        help = "Pronoun"
      } else if speech == "Particle" or speech == "Interrogative Particle" { 
        help = "Particle"
      } else {
        help = speech
      }
    } else if langSettings.at(speech).at(1) == 2 {
      // introduce the main categories of verbs
      if speech == "Verb"{
        if mood == "Participle"{
          help = mood
        } else if mood == "Infinitive"{
         help = mood
       } else {
         help = "Finite Verb"
       }
      } else {
        // Detailed part of speech categories for all other parts
        help = speech
      }
    } else if langSettings.at(speech).at(1) == 3 {
       // introduce the main categories of verbs
      if speech == "Verb"{
        help = mood
      } else {
        // no different from 2 for all other parts than verbs
        help = speech
      }
    }
    // Check if we are using the greek word for this part of speech. If so do not underline it
    if langSettings.at(speech).at(0) == "Greek"{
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
    lines.push(text_pair(word, case, aspectTense, punc, under, help, id))
  
  } else if punc.contains(".") or punc.contains("—"){
    //TODO: check to make sure these are all of the correct ending puctuations
    // Add new line at the end of a sentince
    lines.push(text_pair(word, case, aspectTense, punc, under, help, id))
    lines.push([#v(0.25em)])
    
  } else {
    // Regular word spacing 
    lines.push(text_pair(word, case, aspectTense, punc, under, help, id))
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
  //#extraVocab - list of extra words added in not on vocab list
]
#v(0.8em)
#pagebreak()

// Render the paragraphs
#lines.join()
