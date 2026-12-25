# Plan: Sinosphere — Chinese/Korean Learner Mode Toggle

## Context

Sinosphere is a CJK vocabulary app. The DB already has 119k compound words with 99.9% hangul coverage. The user wants one app with a **persistent toggle** that switches the entire experience between two learner modes:

- **Chinese Mode** — existing app, Chinese-first throughout
- **Korean Mode** — Korean-first throughout, Chinese shown as mnemonic scaffold

The toggle is saved to `localStorage` key `sinosphere_lang_mode`. The app loads in whichever mode was last used. Switching modes re-renders the active tab immediately.

---

## The Two Modes at a Glance

| Surface | Chinese Mode | Korean Mode |
|---|---|---|
| Status bar badge | `ZH` amber | `KR` indigo |
| Dict card hero | Large Hanzi, Pinyin primary, HV bridge, KR chip | Large Hangul, Romaja primary, Hanja chip (links to Chinese cognate) |
| Dict card components | Chiết Tự (Vietnamese etymology) | Hanja root analysis |
| Dict card compounds | Chinese compounds + HV | Korean compounds + Romaja |
| Graph tab | Radical tree (existing) | Korean graph (new — see below) |
| Reader tab | Chinese text → HV/Pinyin | Korean text → Romaja/Hanja |
| Decks tab | HSK grid only (TOPIK hidden) | TOPIK grid only (HSK hidden) |
| Topic collections | HV resonance labels | Sino-Korean % labels |

---

## Change 1: Mode Toggle

### HTML
- Replace the `lang-focus-toggle` row in Settings with a **prominent mode toggle** also placed in the **status bar** area (replacing the badge with a tappable pill: `[ ZH ] [ KR ]`)
- Two-button pill in status bar: `id="mode-zh-btn"` and `id="mode-kr-btn"`

### JS
```javascript
let langMode = 'chinese'; // 'chinese' | 'korean' — persisted

function loadLangMode() {
  langMode = localStorage.getItem('sinosphere_lang_mode') || 'chinese';
  applyLangMode();
}

function setLangMode(mode) {
  langMode = mode;
  localStorage.setItem('sinosphere_lang_mode', mode);
  applyLangMode();
}

function applyLangMode() {
  // Update status bar pill
  // Re-render current active tab
  // Show/hide correct Decks sections
  // Update Dict card if visible
  // Update Reader mode buttons
}
```

Replace existing `langFocus`/`setLangFocus`/`applyLangFocus` with this cleaner `langMode` system. Remove the `langFocus` toggle from Settings Preferences (mode is set from status bar pill, not buried in settings).

---

## Change 2: Dict Card

### Korean Mode data — new `KR_CHARACTERS` constant
8 Korean-centric entries replacing the current Chinese-only `CHARACTERS` object when in Korean mode:

```javascript
const KR_CHARACTERS = {
  '학교': { hangul:'학교', romaja:'hak-gyo', english:'School', topik:1,
             hanja:'學校', hanziSimp:'学校', pinyin:'xuéxiào',
             batchim: false,
             components: [
               { hangul:'학', hanja:'學', romaja:'hak', meaning:'Learn', type:'semantic' },
               { hangul:'교', hanja:'校', romaja:'gyo', meaning:'School/Correct', type:'semantic' },
             ],
             kr_compounds: [
               { term:'학생', romaja:'hak-saeng', hanja:'學生', meaning:'Student', topik:1 },
               { term:'학원', romaja:'hak-won',   hanja:'學院', meaning:'Academy',  topik:3 },
               { term:'학습', romaja:'hak-seup',  hanja:'學習', meaning:'Learning', topik:2 },
             ]},
  // + 7 more: 전화, 중심, 한국, 음악, 시간, 학생, 수영
}
```

### Dict card HTML changes (when Korean mode active)
- `card-symbol`: shows Hangul (e.g. 학교) in the same 7xl position
- `card-pinyin` row → shows Romaja (e.g. hak-gyo) in sky-400
- `card-hanviet` row → shows Hanja (e.g. 學校) in amber with label "Hanja Root"
- Cross-linguistic chips row: `[ 漢字 pinyin ]` · `[ JP onyomi ]` · `[ Strokes ]`
- Components section: "Hanja Analysis" — each syllable's origin character
- Etymology box: removed (no equivalent in Korean — Hanja Analysis covers the semantic decomposition)
- Compounds: Korean compounds with romaja above, Hanja in smaller text

The `loadCharCard()` function branches on `langMode`:
```javascript
function loadCharCard(key) {
  if (langMode === 'korean') {
    const c = KR_CHARACTERS[key]; // key = hangul word e.g. '학교'
    renderKrDictCard(c);
  } else {
    const c = CHARACTERS[key];    // existing path
    renderZhDictCard(c);
  }
}
```

---

## Change 3: Graph Tab (Korean Mode)

### Two sub-views with pill toggle inside the graph header
`id="graph-kr-view"` toggle: `[ Hanja Roots ] [ Conjugation ]`

### Sub-view A: Hanja Family Tree (vocabulary)

**Node types** (4, following Gemini reference):
| Type | Color | Position | Represents |
|---|---|---|---|
| `pivot` | amber `#f59e0b` | top-center | Shared Hanja/Hanzi root (學/학) |
| `kr` | indigo `#6366f1` | right side | Korean Sino-Korean compounds |
| `zh` | red `#ef4444` | left side | Chinese cognates (mnemonic scaffold) |
| `grammar` | emerald `#10b981` | bottom row | Korean grammar chain |

**Graph layout** (absolute-positioned divs + SVG edge layer, matching Gemini style):
```
         [ 学习 ]  [ 학교 ]
         [ 学校 ]  [ 학생 ]
              [ 學/학 ]      ← pivot center
                             [ 학원 ]
    [ 가- ] → [ -았- ] → [ -요 ]   ← grammar chain
```

**Data structure** — 4 pivot datasets:
```javascript
const KR_PIVOT_GRAPHS = {
  '학': { pivot: {title:'學/학', sub:'xué/hak', meaning:'Learn'},
          kr: [ {title:'학교', sub:'hak-gyo', meaning:'School', hanja:'學校', topik:1, batchim:false},
                {title:'학생', sub:'hak-saeng', meaning:'Student', hanja:'學生', topik:1, batchim:true},
                {title:'학원', sub:'hak-won', meaning:'Academy', hanja:'學院', topik:3, batchim:true} ],
          zh: [ {title:'学习', sub:'xuéxí', meaning:'To Study', topik:1},
                {title:'学校', sub:'xuéxiào', meaning:'School', topik:1} ] },
  '전': { /* 電/전 — electricity */ },
  '심': { /* 心/심 — heart */ },
  '수': { /* 水/수 — water */ },
}
```

**Pivot selector** (replaces radical picker): small horizontal scroll of pivot chips at top of Korean graph. Tap a chip to switch the active pivot.

**Controls** (all live in the graph header when Korean mode + Hanja Roots sub-view):
- **Target switcher**: `[ Korean ] [ Chinese ]` pill — Korean default. Switching ZH: lens→20. Switching KR: lens→80.
- **Focus Lens slider**: ZH ←→ KR. Fades opposite-language nodes. Default 75 (KR-weighted).
- **TOPIK filter pills**: All / T1-2 / T3+ — hides nodes above filter threshold.

**Rendering**: `renderKrHanjaGraph(pivotKey)` — rewrite as div-based nodes + SVG edges (matches Gemini's `renderGraph()` approach). Each node is a `<div class="node node-{type}">` with `position:absolute; left:{x}%; top:{y}%`.

**Inspector** (bottom sheet, same `#graph-inspector` reused):
- Korean node selected: Hangul large + romaja + TOPIK badge + English + Hanja root + **Batchim inspector** + **Syllable decomposer**
- Pivot node: side-by-side Chinese/Korean panel (existing pivot drawer content)
- Chinese node: Hanzi + pinyin + meaning + note about cognate

### Sub-view B: Conjugation Web (grammar)

Same formality slider + stem selector + SVG tree as current implementation, but promoted to a first-class view (not hidden behind a layer toggle). Minor tweak: stem at center, branches out to 3 speech-level columns, each column has 3 tense leaves (3×3 = 9 terminal nodes).

---

## Change 4: Reader Tab (Korean Mode)

### New Korean snippets
```javascript
const KR_SNIPPETS = [
  { title: '《어린 왕자》· Snippet',
    words: [
      { text:'사막', romaja:'sa-mak', hanja:'沙漠', english:'Desert', topik:3, isSinoKorean:true },
      { text:'에서', romaja:'e-seo', hanja:null, english:'(location particle)', topik:1, isSinoKorean:false },
      // ...
    ]},
  { title: 'K-Pop Sample', words: [...] },
]
```

### Reader mode buttons (Korean mode)
`[RJ]` Romaja (default) · `[HJ]` Hanja (shows Chinese character above Sino-Korean words) · `[EN]` English

`renderAnnotatedText()` in Korean mode:
- `romaja` mode: rt shows romaja (indigo color)
- `hanja` mode: Sino-Korean words get amber rt showing Hanja; native Korean words get no annotation
- `en` mode: rt shows English

### Custom text paste
`annotateCustomText()` in Korean mode uses a Korean-keyed `fakeAnnotations` map:
```javascript
const KR_FAKE_ANNOTATIONS = {
  '학교': { romaja:'hak-gyo', hanja:'學校', english:'School', topik:1, isSinoKorean:true },
  '전화': { romaja:'jeon-hwa', hanja:'電話', english:'Phone', topik:1, isSinoKorean:true },
  // ~20 entries
}
```

---

## Change 5: Decks Tab

`renderDecks()` branches on `langMode`:
- Chinese mode: shows HSK grid + topic collections. TOPIK section hidden.
- Korean mode: shows TOPIK grid + topic collections. HSK section hidden.

No structural HTML change needed — just toggle visibility of `#hsk-section` and `#topik-section`.

Topic collections: in Korean mode, strip the "Hán-Việt resonance" subtitle and replace with "% Sino-Korean" label. The underlying 12 topics stay the same.

---

## Files to Modify

Only: `/Users/I774690/Documents/personal_development/sinophere/sinosphere_prototype.html`

### Summary of JS additions/changes
| Function | Action |
|---|---|
| `langMode`, `loadLangMode`, `setLangMode`, `applyLangMode` | Replace `langFocus` system |
| `loadCharCard()` | Branch on `langMode` |
| `renderKrDictCard(c)` | New — renders Korean-first dict card |
| `renderZhDictCard(c)` | Rename from current inline render logic |
| `renderKrHanjaGraph(pivotKey)` | New — div+SVG Korean vocabulary graph |
| `applyFocusLens()` | New — fades ZH/KR nodes by slider value |
| `switchTargetLanguage(lang)` | New — KR/ZH top button, sets lens |
| `filterTopik(level)` | New — TOPIK pill filter |
| `switchKrGraphView(view)` | New — toggles Hanja Roots / Conjugation |
| `renderAnnotatedText()` | Updated — handles `romaja`/`hanja`/`english` modes |
| `annotateCustomText()` | Updated — Korean path uses `KR_FAKE_ANNOTATIONS` |
| `renderDecks()` | Updated — show/hide HSK vs TOPIK by mode |
| `renderReaderModeButtons()` | Updated — RJ/HJ/EN in Korean mode |

### New data constants
| Constant | Purpose |
|---|---|
| `KR_CHARACTERS` | 8 Korean dict card entries |
| `KR_PIVOT_GRAPHS` | 4 pivot datasets for Hanja Family Tree |
| `KR_SNIPPETS` | 2 Korean reader snippets |
| `KR_FAKE_ANNOTATIONS` | ~20 Korean words for custom text annotation |

Existing constants retained: `CHARACTERS`, `GRAPH_DATA`, `SNIPPETS`, `CONJ_DATA`, `TOPIK_DECKS`, `HSK_DECKS`, `TOPIC_DECKS`, `CJK_PIVOTS`, `JAMO`.

---

## Verification

1. Toggle `[ ZH ] [ KR ]` in status bar — badge flips, active tab re-renders
2. Reload page — mode persists from localStorage
3. **Korean Dict**: tap 학교 — large Hangul, romaja, Hanja chip shows 學校
4. **Korean Graph → Hanja Roots**: pivot 學/학 center, Korean nodes right, Chinese left, faded
5. Focus Lens drag → Chinese nodes fade when near KR end
6. TOPIK filter T1-2 → T3+ nodes hidden
7. **Korean Graph → Conjugation**: stem selector + formality slider update tree live
8. **Korean Reader**: seeded snippet shows romaja above tokens; HJ mode shows Hanja above Sino-Korean words
9. **Korean Decks**: TOPIK grid visible, HSK grid hidden
10. **Chinese Decks**: HSK grid visible, TOPIK grid hidden
11. `node --check` on extracted JS — zero errors

---

# Phase 6: Fun & Discovery Features

## Feature A — Cognate Hunt (in-app mini-game)

**Concept:** Show a Chinese character → 4 Korean words → tap the one that shares the same Hanja root. 10 rounds per session, score revealed at end.

**Game loop:**
1. Pick a random `compound_words` entry where `hangul IS NOT NULL` and `simplified` has a known Hanja root
2. Correct answer: one Korean word sharing that root (via `getKoreanRelated()`)
3. Distractors (3): Korean words at same `topik_level` but different Hanja roots
4. After each answer: reveal the connection — e.g. 明 → 명 (myeong) → bright, and the VN HV reading MINH
5. End screen: score + "X/10 roots discovered"

**UI:** New entry in Practice tab alongside Daily Practice. Full-screen game view, card-flip animation on answer reveal.

**Data:** Fully offline — `compound_words` + `word_characters` + `characters` tables have everything needed. No new DB columns required.

**Files to create/modify:**
- `app/lib/features/practice/cognate_hunt_screen.dart` (new)
- `app/lib/features/practice/cognate_hunt_provider.dart` (new)
- `app/lib/features/practice/practice_screen.dart` (add entry point)

---

## Feature B — Trilingual Similarity Score

**Concept:** On any dict card entry (ZH or KR mode), show a phonetic similarity meter comparing the Chinese, Korean, and Vietnamese readings of the same word. Makes the ZH↔KR↔VN connection feel like a discovery.

**Display:** A compact widget below the definition row:
```
ZH xuéxí  ←──●──→  KR hakseup   ▓▓▓▓▓░░░░░  72% cognate
                    VN HỌC TẬP   ▓▓▓▓▓▓▓░░░  81% cognate
```
Color scale: green (>70%) = close cognate, amber (40–70%) = partial, red (<40%) = false friend / different root.

**Scoring algorithm (offline, no AI):**
- Normalize pinyin and romaja to base consonants (strip tones, vowel variants)
- Compute consonant-sequence overlap (longest common subsequence ratio)
- HV score: compare HV syllable initials to pinyin initials (high correlation for Sino-Vietnamese)

**UI:** Collapsible widget in `word_enrichment.dart` or as a new panel in the dict card, shown in both ZH and KR modes when `hangul` and `hanViet` are both present.

**Files to create/modify:**
- `app/lib/core/utils/phonetic_similarity.dart` (new — scoring logic)
- `app/lib/features/dict_card/widgets/similarity_panel.dart` (new)
- `app/lib/features/dict_card/dict_card_screen.dart` (wire in panel)

---

## Feature C — Full App Localization (EN / VI)

**Concept:** User setting to switch the entire app UI between English and Vietnamese. AI explanation language follows the same setting.

**Scope:**
- Extract all hardcoded strings (~150+) into ARB files using `flutter_localizations` + `intl`
- Two translation files: `app_en.arb` + `app_vi.arb`
- AI system prompt language controlled by the same preference
- Setting lives in Settings screen: "App language: English / Tiếng Việt"

**Why deferred:** ~1 week of work, mostly string extraction. Best done after core features are stable and there's user traction to justify it.
