# Bibbia Multilingua for Omarchy

![License](https://img.shields.io/badge/license-MIT-green)
![Bible texts](https://img.shields.io/badge/Bible%20texts-Public%20Domain-blue)

A status-bar widget for [Omarchy](https://omarchy.org/) that scrolls Bible
verses across your bar — the **complete Bible** (all 66 books) in **9
translations** and 7 languages, fully **offline**, with a reading popup and a
one-click language switcher.

<!-- Add a screenshot of the bar widget here as preview.png
![preview](preview.png)
-->

## Features

- **Whole-Bible offline ticker** — every verse of all 66 books is bundled as
  local JSON; no network calls at runtime.
- **9 translations / 7 languages** — Riveduta 1927 & Giovanni Diodati 1649
  (🇮🇹 Italiano), World English Bible & King James Version (🇬🇧 English),
  Sagradas Escrituras 1569 (🇪🇸 Español), Darby (🇫🇷 Français), Luther 1545
  (🇩🇪 Deutsch), Almeida Atualizada (🇵🇹 Português), Vulgata Clementina
  (🏛️ Latina).
- **Reading popup** — left-click the widget to open a card with the current
  verse, its reference and translation. Flag chips at the top switch
  translation instantly (the active one is outlined with the theme accent).
- **Book navigation** — "Previous book" / "Next book" buttons walk through
  Genesis → Revelation inside the popup.
- **Smart ticker** — shuffled verse rotation with no immediate repeats,
  short-verse preference so lines stay readable, pause on hover, speed and
  width configurable from the widget settings.
- **Themed** — uses the Omarchy shell design kit (`qs.Ui`), so it follows
  your active Omarchy theme automatically.

## Install

Copy or clone this repository into your plugins folder:

```bash
omarchy plugin add https://github.com/YOUR_USERNAME/omarchy-bibbia-multilingua.git
```

Then enable **Bibbia Multilingua** from the Plugin Manager, or:

```bash
omarchy plugin enable gcap0n1.bibbia center
```

## Remove

```bash
omarchy plugin remove gcap0n1.bibbia
```

## Usage

| Input | Action |
|---|---|
| Left-click | Open/close the reading popup |
| Right-click | Next verse immediately |
| Wheel up/down | Next/previous verse |
| 🏁 flag chips (popup) | Switch translation/language |

### Widget settings

Open the Plugin Manager settings for the widget to tune:

- **Passage interval** (10–300 s)
- **Ticker width** (200–800 px)
- **Scroll speed** (20–120 px/s)
- **Pause on hover**
- **Default translation**

You can also switch translation live from the popup's flag chips.

## Data source and licensing

All Bible texts are taken from [api.getbible.net](https://getbible.net)
(v2 API dumps) and are **Public Domain**:

| id | Translation | License |
|---|---|---|
| `riveduta` | Riveduta 1927 | Public Domain |
| `giovanni` | Giovanni Diodati 1649 | Public Domain |
| `web` | World English Bible | Public Domain |
| `kjv` | King James Version | Public Domain |
| `sse` | Sagradas Escrituras 1569 | Public Domain |
| `darby` | Darby | Public Domain |
| `luther1545` | Luther 1545 | Public Domain |
| `almeida` | Almeida Atualizada | Public Domain |
| `vulgate` | Vulgata Clementina | Public Domain |

The plugin code itself is MIT licensed (see `LICENSE`). Bible text files in
`data/` are Public Domain; see `NOTICE.md`.
