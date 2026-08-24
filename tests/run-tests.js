#!/usr/bin/env node
// Smoke tests for Model.js — runnable outside QML with plain node:
//   node tests/run-tests.js
const fs = require('fs')
const path = require('path')

let src = fs.readFileSync(path.join(__dirname, '..', 'Model.js'), 'utf8')
src = src.replace('.pragma library', '')
const M = new Function(src + '; return { TRANSLATIONS, translationLabel, isValidTranslation, bookUrl, parseBook, normalizeText, tickerFriendly, reference, displayText };')()

let failures = 0
function check(name, cond) {
  console.log((cond ? 'PASS' : 'FAIL') + ' ' + name)
  if (!cond) failures++
}

check('9 translations registered', M.TRANSLATIONS.length === 9)
check('valid translation accepted', M.isValidTranslation('riveduta'))
check('invalid translation rejected', !M.isValidTranslation('nope'))

for (const t of M.TRANSLATIONS) {
  const raw = fs.readFileSync(path.join(__dirname, '..', 'data', t.id, '19.json'), 'utf8')
  const rows = M.parseBook(raw)
  check(t.id + ': Psalms parsed (>2000 verses)', rows.length > 2000)
  check(t.id + ': first row has book/chapter/verse/text', !!rows[0].book && rows[0].chapter === 1 && rows[0].verse === 1 && rows[0].text.length > 0)
  check(t.id + ': displayText carries reference', /\d+:\d+/.test(M.displayText(rows[10])))
}

check('normalizeText strips footnotes', M.normalizeText('  «nota» testo   doppio  ') === 'testo doppio')
check('bookUrl shape', M.bookUrl('/plugins/x', 'web', 43).endsWith('/plugins/x/data/web/43.json'))
process.exit(failures ? 1 : 0)
