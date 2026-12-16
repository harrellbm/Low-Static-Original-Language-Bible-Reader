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

#let data = csv("../bsb_resources/1_John_Morph.tsv", delimiter: "\t")

//TODO: Finish adding in full parts of speech codes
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
//#data.at(0).at(31)

// Needed Columns from TSV file
#let verseid = 10
#let greCol = 4

#let engCol = 21
#let engPuncCol = 22

#let speechCol = 23
#let caseCol = 24
#let gendCol = 25
#let numCol = 26
#let persCol = 27
#let aspectCol = 28
#let moodCol = 29
#let voiceCol = 30
#let degCol = 31 



// Toggle parts of speech "Greek" or "English"
  // Helper Family (Uninflected) Parts of Speech
#let adve = "English" // Adverb
#let conj = "Greek" // Conjuction
#let part = "Greek" // Particle
#let prep = "Greek" // Preposition
#let inte = "English" // Interjection
// #let intPart = "Greek" // Interrogative Particle
    
  // Noun Family (Case, Gender, Number) Parts of Speech
#let arti = "Greek" // Article
#let adje = "English" // Adjective
#let DPro = "English" // Demonstrative Pronoun
#let IPro = "English" // Interrogative/Indefinite Pronoun
#let noun = "English" // Noun
#let RecPro = "English" // Reciprocal Pronoun
#let RelPro = "English" // Relative Pronoun
    
  // Noun Family B (Case, Gender, Number, Person) Parts of Speech
#let PPro = "Greek" //Personal Pronoun
#let RefPro = "English" //Reflexive Pronoun

  // Finite Verb Family (Aspect, Mood, Voice, Number, Person) Parts of Speech
        // Infinite Verb Family (Aspect, Voice) Parts of Speech
        // Participle Verb Family (Aspect, Voice, Case, Gender, Number) Parts of Speech
#let verb = "English"
  // Miscellaneous Parts of Speech    
// #let heb = "Greek" // Hebrew Word
// #let aram = "Greek" // Aramaic Word
// #let indec = "Greek" // Indeclinable


#let langSettings = (conj:conj, adve:adve, prep:prep, arti:arti, adje:adje, PPro:PPro, DPro:DPro, IPro:IPro, RelPro:RelPro, RecPro:RecPro, RefPro:RefPro, part:part, inte:inte, verb:verb, noun:noun)

// Toggle if help words are displayed or not
#let conj = false
#let adve = true
#let prep = false
#let arti = false
#let adje = true
#let PPro = false
#let DPro = true
#let IPro = true
#let RelPro = true
#let RecPro = true
#let RefPro = true
#let part = true
#let inte = true
#let verb = true
#let noun = true

#let helpSettings = (conj:conj, adve:adve, prep:prep, arti:arti, adje:adje, PPro:PPro, DPro:DPro, IPro:IPro, RelPro:RelPro, RecPro:RecPro, RefPro:RefPro, part:part, inte:inte, verb:verb, noun:noun)

/*
## Legend
NAV-DoG - Image of a sailor dog
- Nominative - Red
- Accusative - Blue
- Vocative - Green
- Dative - Orange
- Genitive - Purple

- Underline all English words that group together
- Only colors in the text to start working on memorizing which case goes with which color. We will build on that in the future.
*/
// Colors to help identify word cases
#let case_colors = (
  nomi:orange,
  accu:red,
  geni:olive,
  dati:blue,
  voca:purple,
  regu:black
)

// Printed legend on top of page
#let colorLegend = [
  Color Legend: #text(fill:case_colors.nomi)[Nominative] #text(fill:case_colors.accu)[Accusative] #text(fill:case_colors.geni)[Genitive] #text(fill:case_colors.dati)[Dative] #text(fill:case_colors.voca)[Vocative]
]

//Choose the color for word by Case
#let case_color_pick(color) = {
  let tint
  if color == "Nominative" {
    tint = case_colors.nomi
  } else if color == "Accusative" {
    tint = case_colors.accu
  } else if color == "Genitive" {
    tint = case_colors.geni
  } else if color == "Dative" {
    tint = case_colors.dati
  } else if color == "Vocative" {
    tint = case_colors.voca
  } else {
    tint = case_colors.regu
  }
  return tint
}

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
    grid.cell(langSettings.adve), 
    grid.cell(if helpSettings.adve [Yes] else [No]),
    
      grid.cell([Conjunctions]),
    grid.cell(langSettings.conj),
    grid.cell(if helpSettings.conj [Yes] else [No]),
    
      grid.cell([Interjections]),
    grid.cell(langSettings.inte),
    grid.cell(if helpSettings.inte [Yes] else [No]),
  
        grid.cell([Particles]),
    grid.cell(langSettings.part),
    grid.cell(if helpSettings.part [Yes] else [No]),
    
      grid.cell([Prepositions]),
    grid.cell(langSettings.prep),
    grid.cell(if helpSettings.prep [Yes] else [No]),
  )
   #v(1em)
  #grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    stroke: rgb(10,10,10),
    rows: (1.4em),
    inset: 0.4em,
    grid.cell(colspan: 3, [*Noun Family* (Case Based)]),
    grid.cell([*Part of Speech*]),
    grid.cell([*Language*]),
    grid.cell([*Help*]),
    
      grid.cell([Article]),
    grid.cell(langSettings.arti),
    grid.cell(if helpSettings.arti [Yes] else [No]),
    
      grid.cell([Adjective]),
    grid.cell(langSettings.adje),
    grid.cell(if helpSettings.adje [Yes] else [No]),
    
      grid.cell([Personal Pronouns]),
    grid.cell(langSettings.PPro),
    grid.cell(if helpSettings.PPro [Yes] else [No]),
    
      grid.cell([Demonstrative Pronouns]),
    grid.cell(langSettings.DPro),
    grid.cell(if helpSettings.DPro [Yes] else [No]),
    
      grid.cell([Interrogative Pronouns]),
    grid.cell(langSettings.IPro),
    grid.cell(if helpSettings.IPro [Yes] else [No]),
  
        grid.cell([Reciprocal Pronouns]),
    grid.cell(langSettings.RecPro),
    grid.cell(if helpSettings.RecPro [Yes] else [No]),
    
      grid.cell([Relative Pronouns]),
    grid.cell(langSettings.RelPro),
    grid.cell(if helpSettings.RelPro [Yes] else [No]),
    
      grid.cell([Reflexive Pronouns]),
    grid.cell(langSettings.RefPro),
    grid.cell(if helpSettings.RefPro [Yes] else [No]),
  
        grid.cell([Noun]),
    grid.cell(langSettings.noun),
    grid.cell(if helpSettings.noun [Yes] else [No]),
  )
  #v(1em)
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
    
        grid.cell([Verb]),
    grid.cell(langSettings.verb),
    grid.cell(if helpSettings.verb [Yes] else [No]),
    // Decide how to handle Participles and Infinatives later
    )
  ])
}

// format pairs of words staking main word on top of help word
#let text_pair(word, subword, color, punc, under, help, verse) = {
  let tint = case_color_pick(color)
  let styledWord 
  let helpWord = ""

  // Check if word is english and underline if it is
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

// Pair English text, Greek text, Part of speech, Case, and English Puncuation columns
#let pair = engWords.zip(greWords, speech, case, punc, verse)

#align(center)[#text(size:2em, strong(sym.maltese + " " + sym.dash.wave + " " + title + " " + sym.dash.wave + " " + sym.maltese))]
#v(-0em)
#layer_chart(langSettings)
#v(0.5em)
#colorLegend
#v(0.8em)
#pagebreak()

// Display as paragraphs and space for commas and periods
#let lines = () 
#for (engWord, greWord, speech, case, punc, verse) in pair {
  let word = engWord
  let under = true
  let help = true
  let id = ""

  // Check to see if we have a verse id at this word or not
  if verse != "" {
    id = verse
  }

  // Check if we displaying the help word or not
  if speech == "Conjunction" {
    help = helpSettings.conj
  } else if speech == "Adverb" {
    help = helpSettings.adve
  } else if speech == "Preposition" { 
    help = helpSettings.prep
  } else if speech == "Article" {
    help = helpSettings.arti
  } else if speech == "Adjective" {
    help = helpSettings.adje
  } else if speech == "Personal Pronoun" {
    help = helpSettings.PPro
  } else if speech == "Demonstrative Pronoun" { 
    help = helpSettings.DPro
  } else if speech == "Interrogative Pronoun" {
    help = helpSettings.IPro
  } else if speech == "Relative Pronoun" {
    help = helpSettings.RelPro
  } else if speech == "Reciprocal Pronoun" {
    help = helpSettings.RecPro
  } else if speech == "Reflexive Pronoun" {
    help = helpSettings.RefPro
  } else if speech == "Verb" {
    help = helpSettings.verb
  }  else if speech == "Particle" {
    help = helpSettings.part
  } else if speech == "Interjection" {
    help = helpSettings.inte
  } else if speech == "Noun" {
    help = helpSettings.noun
  }

  // Check if we are using the greek word and if so do not underline it
  if speech == "Conjunction" and langSettings.conj == "Greek"{
    word = greWord
    under = false
  } else if speech == "Adverb" and langSettings.adve == "Greek"{
    word = greWord
    under = false
  } else if speech == "Preposition" and langSettings.prep == "Greek"{ 
    word = greWord
    under = false
  } else if speech == "Article" and langSettings.arti == "Greek"{
    word = greWord
    under = false
  } else if speech == "Adjective" and langSettings.adje == "Greek"{
    word = greWord
    under = false
  } else if speech == "Personal Pronoun" and langSettings.PPro == "Greek"{
    word = greWord
    under = false
  } else if speech == "Demonstrative Pronoun" and langSettings.DPro == "Greek"{ 
    word = greWord
    under = false
  } else if speech == "Interrogative Pronoun" and langSettings.IPro == "Greek"{
    word = greWord
    under = false
  } else if speech == "Relative Pronoun" and langSettings.RelPro == "Greek"{
    word = greWord
    under = false
  } else if speech == "Reciprocal Pronoun" and langSettings.RecPro == "Greek"{
    word = greWord
    under = false
  } else if speech == "Reflexive Pronoun" and langSettings.RefPro == "Greek"{
    word = greWord
    under = false
  } else if speech == "Verb" and langSettings.verb == "Greek"{
    word = greWord
    under = false
  } else if speech == "Particle" and langSettings.part == "Greek"{
    word = greWord
    under = false
  } else if speech == "Interjection" and langSettings.inte == "Greek" {
    word = greWord
    under = false
  } else if speech == "Noun" and langSettings.noun == "Greek" {
    word = greWord
    under = false
  }

  if word == "" or word == " "{
    //Don't print anything for empty rows
  } else if id != "" {
    lines.push([#v(0.5em)])
    //lines.push([#v(0.5em)])
    lines.push([#text(baseline: -1em)[*#verse.slice(verseslice)*]])
    lines.push([#h(1em)])
    lines.push(text_pair(word, speech, case, punc, under, help, id))
  
  } else if punc.contains(".") or punc.contains("—"){
    //TODO: check to make sure these are all of the correct ending puctuations
    // Add new line at the end of a sentince
    lines.push(text_pair(word, speech, case, punc, under, help, id))
    lines.push([#v(0.25em)])
  } else {
    // Regular word spacing 
    lines.push(text_pair(word, speech, case, punc, under, help, id))
  }
}

// Render the paragraphs
#lines.join()
