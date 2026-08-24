// Pure logic for the Bibbia Multilingua plugin. No QML imports here so the
// functions stay unit-testable.
//
// Verse data layout: data/<translationId>/<bookNr>.json holds one whole book
// as dumped from api.getbible.net v2 (Public Domain): { name, chapters:
// [{ chapter, verses: [{ verse, text }] }] }. Books.js maps every
// translation to its 66 book entries { nr, name, chapters }.

.pragma library

var TRANSLATIONS = [
  { id: "riveduta", label: "Riveduta 1927", language: "Italiano", flag: "🇮🇹" },
  { id: "giovanni", label: "Giovanni Diodati 1649", language: "Italiano", flag: "🇮🇹" },
  { id: "web", label: "World English Bible", language: "English", flag: "🇬🇧" },
  { id: "kjv", label: "King James Version", language: "English", flag: "🇬🇧" },
  { id: "sse", label: "Sagradas Escrituras 1569", language: "Español", flag: "🇪🇸" },
  { id: "darby", label: "Darby", language: "Français", flag: "🇫🇷" },
  { id: "luther1545", label: "Luther 1545", language: "Deutsch", flag: "🇩🇪" },
  { id: "almeida", label: "Almeida Atualizada", language: "Português", flag: "🇵🇹" },
  { id: "vulgate", label: "Vulgata Clementina", language: "Latina", flag: "🏛️" }
]

function translationLabel(id) {
  for (var i = 0; i < TRANSLATIONS.length; i++)
    if (TRANSLATIONS[i].id === id) return TRANSLATIONS[i].label + " · " + TRANSLATIONS[i].language
  return String(id)
}

function isValidTranslation(id) {
  for (var i = 0; i < TRANSLATIONS.length; i++)
    if (TRANSLATIONS[i].id === id) return true
  return false
}

// Local file URL of a book dump inside this plugin's own directory.
function bookUrl(pluginDir, translationId, bookNr) {
  return pluginDir + "/data/" + translationId + "/" + bookNr + ".json"
}

// Parse one api.getbible.net book dump into flat verse rows with normalized
// text (trimmed, internal whitespace collapsed, footnote markers removed).
function parseBook(raw) {
  var data = JSON.parse(String(raw || ""))
  var chapters = data.chapters || []
  var out = []
  for (var c = 0; c < chapters.length; c++) {
    var verses = chapters[c].verses || []
    for (var v = 0; v < verses.length; v++) {
      out.push({
        book: String(data.name || ""),
        bookNr: Number(data.nr) || 0,
        chapter: Number(chapters[c].chapter) || 0,
        verse: Number(verses[v].verse) || 0,
        text: normalizeText(verses[v].text)
      })
    }
  }
  return out
}

function normalizeText(text) {
  var t = String(text || "")
  // getbible dumps carry Strong/footnote markers like «...» in some translations.
  t = t.replace(/«[^»]*»/g, "")
  t = t.replace(/\s+/g, " ")
  return t.replace(/^\s+|\s+$/g, "")
}

// Fisher–Yates shuffle returning a new array.
function shuffled(rows) {
  var indexes = []
  for (var i = 0; i < rows.length; i++) indexes.push(i)
  for (var cursor = indexes.length - 1; cursor > 0; cursor--) {
    var swapWith = Math.floor(Math.random() * (cursor + 1))
    var held = indexes[cursor]
    indexes[cursor] = indexes[swapWith]
    indexes[swapWith] = held
  }
  return indexes
}

// True when a verse is short enough to read comfortably on the ticker.
function tickerFriendly(row) {
  return row && row.text.length <= 220
}

// Pick a deterministic-feeling random start: a Psalm or Gospel verse when
// possible, any verse otherwise. Returns an index into rows.
function seedIndex(rows) {
  var preferred = []
  for (var i = 0; i < rows.length; i++) {
    var r = rows[i]
    if ((r.bookNr === 19 || r.bookNr === 43) && tickerFriendly(r)) preferred.push(i)
  }
  var pool = preferred.length ? preferred : []
  if (!pool.length) for (var j = 0; j < rows.length; j++) pool.push(j)
  return pool[Math.floor(Math.random() * pool.length)]
}

// Reference string like "Salmi 23:1" without duplicating the book name.
function reference(row) {
  return row.book + " " + row.chapter + ":" + row.verse
}

// Display line for the bar ticker and popup header.
function displayText(row) {
  return row.text + "  —  " + reference(row)
}
