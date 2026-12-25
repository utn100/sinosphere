# Product Requirement Document (PRD)
## Sinosphere Rosetta

**Document Version:** 3.0.0
**Date:** December 25, 2026 (v2.0.0: August 13, 2026)
**Status:** v1.0.3 shipped on Android · Web app on preview channel
**Target Platforms:** Android (shipped) · Web / desktop browser (preview) · iOS (planned)

> **What changed in v3.0:** the document now records what is actually built. Each feature section has an **As built** summary plus a **Not yet built** list for items from v2.0 that are still open. New sections cover the web app, pronunciation and read-aloud, practice, daily word, app language (EN/VI) and discovery features. See §0 for the one-page status.

---

# 0. Release Status (December 2026)

| Area | Status | Notes |
| :--- | :--- | :--- |
| Unified Character Card (ZH) | ✅ Shipped | Chiết Tự tree, etymology story, compounds, word relations, pronunciation |
| Korean mode (KR) | ✅ Shipped | Word card, Hanja analysis, KR compounds, KR graph, TOPIK decks, KR Reader |
| Graph Explorer | ✅ Shipped | Focal / component / sibling / compound rings, 214 radicals, "Sounds like" ring, constellation |
| Smart Reader | ✅ Shipped | Segmentation, PY/HV, OCR, translation, harvest, history, **read-aloud** |
| Decks & Collections | ✅ Shipped | HSK 1–7, TOPIK bands, topic packs, custom decks, bookmarks, memorized progress |
| Practice | ✅ Shipped | Handwriting quiz (daily + single word), AI practice-reading stories |
| Daily Word notification | ✅ Shipped (Android) | Mode-aware, configurable time, tap opens the word |
| Pronunciation (TTS) | ✅ Built, in testing | Device voices; word 🔊 everywhere + passage read-aloud |
| App language EN / VI | ✅ Shipped | Switchable in-app; curated Vietnamese definitions |
| Web app | 🟡 Preview | Firebase Hosting, real URLs, desktop two-pane layout |
| Anki / CSV export | ⏳ Not built | |
| User-grown graph (+ Add word) | ⏳ Not built | Bookmarks/memorized feed the constellation instead |
| AI dictionary fallback, text difficulty scorer, grammar notes | ⏳ Not built | |
| Conversational explainer, personalised suggestions | ⏳ Not built | Phase 6 |
| iOS release | ⏳ Not started | Code is cross-platform; not submitted |

---

# 1. Executive Summary & Vision

### 1.1 Overview
**Sinosphere Rosetta** is a specialized, information-dense dictionary, text parser, and interactive component graph explorer tailored specifically for Vietnamese-English bilingual learners of East Asian languages (Mandarin Chinese & Sino-Korean).

Unlike conventional language learning apps that emphasize gamification, streak mechanics, or artificial mnemonics, Sinosphere Rosetta bridges **etymological component logic (Chiết tự)**, **Hán-Việt semantic anchoring**, and **English analytical precision** into a cohesive, offline-first experience — augmented by AI for coverage beyond the curated database.

### 1.2 Core Vision
To unlock the "Sinosphere Code" for bilingual learners by visualizing Chinese and Sino-Korean characters not as isolated symbols to be memorized by rote, but as an interconnected network of structural radicals (*bộ thủ*), phonetic roots, and shared East Asian semantic evolution — with a personal graph that grows as the learner reads and discovers new words.

### 1.3 Product Principles (confirmed in v1.0)
- **Discovery over drilling** — features that reveal connections (graph, "Sounds like", browse by Hán-Việt sound, character of the day) are preferred over streaks, XP or spaced-repetition mechanics
- **Hán-Việt first** — the Vietnamese reading is always visible and prominent, never a sub-menu
- **Offline-first** — the dictionary, graph, Reader segmentation and pronunciation work without a network; AI is additive and cached

---

# 2. User Persona & Problem Statement

### 2.1 Target Persona
- **Language Background:** Native/fluent in Vietnamese, fluent/proficient in English, actively learning Mandarin Chinese (HSK 1–9) and/or Korean (TOPIK 1–6)
- **Workflow Preference:** Prefers a modern, sleek interface in English **or Vietnamese** (both supported since v1.0.3), and relies heavily on Hán-Việt cognates as an immediate, high-bandwidth semantic bridge to Chinese and Korean vocabulary
- **Secondary persona:** Chinese ↔ Korean cross-learners who use the shared Hanja layer

### 2.2 Core Pain Points
1. **The Hán-Việt Disconnect:** Western Chinese/Korean dictionary apps either relegate Hán-Việt readings to deeply buried sub-menus or ignore them completely
2. **Outdated Local Apps:** Existing Vietnamese-developed Hán-Việt dictionaries feature obsolete UIs, lack interactive radical breakdown, and lack integration with modern English dictionary databases
3. **Isolated Memory Silos:** Standard vocabulary apps treat characters as discrete items rather than nodes in a shared structural network, missing the opportunity to leverage component reuse (*bộ thủ*)
4. **DB Coverage Gaps:** No offline dictionary covers 100% of real-world text — song lyrics, news articles, and social media use vocabulary outside any fixed wordlist

---

# 3. Product Positioning & Unique Value Proposition

| Feature Dimension | Traditional VN Dictionaries | Western Apps (Pleco / Skritter) | Sinosphere Rosetta |
| :--- | :--- | :--- | :--- |
| **Hán-Việt Integration** | Primary (Static text) | Hidden / Third-Party Add-on | **Primary Semantic Anchor (Unified View)** |
| **UI/UX Design** | Legacy / Outdated | Functional / Utility-first | **Modern, Sleek, EN or VI UI** |
| **Decomposition Model** | Text list of radicals | Academic or missing | **Interactive Tree & Visual Graph** |
| **Etymological Logic** | Minimal | Text-heavy paleography | **Curated + AI Chiết Tự stories in Vietnamese** |
| **Text Ingestion** | Basic copy-paste | External document reader | **Annotated Smart Reader + OCR + read-aloud** |
| **Multi-Language Scope** | Single Language | Single Language | **Sinosphere Cross-Language Bridge (CN + KR)** |
| **Pronunciation** | Rare | Recorded audio (paid add-ons) | **Device voices for every word + passage read-aloud** |
| **Personalization** | None | Bookmarks only | **Bookmarks, memorized progress, custom decks, constellation glow, AI practice stories** |
| **Platforms** | Desktop / legacy mobile | Mobile | **Android + Web (desktop two-pane)** |

---

# 4. Feature Specifications & Functional Requirements

A **ZH / KR language-mode pill** in the top bar switches the whole app between Chinese and Korean. Each mode reshapes the Dict, Graph, Reader and Decks tabs; the accent colour shifts (coral for ZH, indigo for KR).

---

## Feature 1: Unified Character Card (P0) — ✅ Shipped

**As built (ZH mode):**
- **Hero:** character at 72px, Pinyin with 🔊, HSK badge, bookmark, copy-link (web) and ✎ practice buttons
- **Cognate strip:** **Hán-Việt** reading (bold uppercase, amber, always on one line), Korean Hanja reading, stroke count. Tapping the Hán-Việt reading opens **Browse by Hán-Việt sound** (Feature 11)
- **Definition** in the selected app language (curated Vietnamese definitions where available, else English)
- **"How it's built" (Chiết Tự):** component tiles colour-coded by role — *semantic (Biểu ý)* emerald, *phonetic (Biểu âm)* blue, *pictographic (Tượng hình)* purple — each with its own pinyin, Hán-Việt and meaning; tap to open that component's card. The **Explore Component Graph** button lives inside this card on every layout
- **Memory trick / etymology story** (Vietnamese): bundled for HSK 1–6 (curated overrides for weak stories), generated by AI and cached for the rest
- **Frequent compounds**, ordered by Hán-Việt resonance; tap opens the word sheet
- **Word sheet** (compound): tappable characters, Hán-Việt + pinyin, definition, HSK badge, bookmark, **synonyms / antonyms / example sentences** (with pinyin and translation), 🔊 and ✎ in the top row
- **Character of the day** badge when the card is today's character (Feature 11)

**Changed from v2.0:** Japanese Onyomi is in the database but not shown on the card (space given to Hanja + strokes). The graph teaser became the "Explore Component Graph" button inside "How it's built".

---

## Feature 2: Interactive Node Graph Explorer (P0) — ✅ Shipped

**As built:** a custom `CustomPainter` canvas (no third-party graph library) inside an `InteractiveViewer` — pinch-zoom, pan, tap, long-press.

### Graph Topology (as built)
The graph is centred on a **focal** character or word rather than a fixed radical root:
1. **Focal node** — the character being explored (amber/coral). Shows its **own compound words** directly
2. **Component ring** — its building blocks, coloured by role (semantic / phonetic / pictographic)
3. **Sibling ring** — characters sharing the same component; tap one to pivot the whole graph
4. **Compound nodes** — words using a character, paginated (5 per page, `+` / `−`), ordered by Hán-Việt resonance
5. **"Sounds like" ring** (pink, `AppTheme.soundAlike`) — characters with the same pinyin syllable, grouped into sound families
6. **Constellation** — characters and words the learner has bookmarked or memorized glow in the graph, so the personal network becomes visible

### Interactions
| Action | Result |
| :--- | :--- |
| Tap component | Expand sibling characters sharing it |
| Tap sibling / character | Expand its compound words |
| Tap focal | Close open branches / open its card |
| Long-press character | Open its Dict card |
| Tap compound | Word sheet (side panel on desktop) |
| Radical picker | Full 214 Kangxi radicals |
| Download (web) | Save the graph as PNG |

On desktop, clicking a node updates the dictionary card beside the graph (two-pane Explore). The latest focal change always wins if requests race.

### Korean graph (KR mode)
Builds **Hanja pivots** from a Korean word: Chinese words on the left, Korean words on the right, joined through shared Hanja. Includes a **Focus Lens** slider (ZH ↔ KR weighting), pivot chips, and for verbs a conjugation / formality view (casual, polite, formal). Native Korean words show a "no Hanja pivot" state.

### Not yet built (from v2.0)
- Filter toggle *All / Strong cognates / My words* and resonance-weighted node styling
- **User-grown graph** (`+ Add word` form, violet dashed user nodes). The constellation covers part of this need

---

## Feature 3: Smart Reader & Lyrics Parser (P0) — ✅ Shipped

### Text Processing Pipeline (as built)
1. **Input** — paste, type, seeded samples (ZH: 明日歌, 静夜思, 千字文, 常用成语, 道德经; KR: 어린 왕자, K-Pop 가사, 일상 표현), or **From image** (on-device ML Kit OCR, Chinese or Korean script by mode, camera or gallery)
2. **Segmentation** — greedy longest-match (up to 8 characters) against the compound-word database, run in an isolate. Korean mode segments Hangul runs and links Sino-Korean words to their Hanja
3. **DB lookup** — pinyin, Hán-Việt, definition per token
4. **Interlinear render** — PY and HV annotations toggle independently (both / one / none); KR mode has a **Highlight** mode (Sino-Korean amber, native indigo)

### Tap-to-Lookup
Tap any token → word sheet (bottom sheet on phone, inline panel on desktop): tappable characters / Hanja chips, readings, definition, bookmark, word relations, 🔊 and ✎. Long-press a token → open it in the graph.

### Read Aloud (new in v3.0)
- ▶ / ⏸ / ⏹ and a speed chip (0.6× · 0.8× · 1×) on the annotated passage card
- The passage is split into sentences (。！？!?.… and line breaks) and **each sentence is spoken whole** by the device voice, so phrasing, tone sandhi and Korean sound changes stay natural; the current sentence is highlighted and kept on screen
- Pause replays the current sentence from its start; playback stops when the passage, language mode or tab changes

### Translation
Offline word-by-word gloss always available; **AI natural translation** on demand (Claude / Gemini / GPT-4o mini / custom endpoint), cached locally.

### Vocabulary Harvest & History
- Harvest panel: star words → bulk-save to bookmarks or a new deck
- Every annotated text is auto-saved to reading history (title, date, tokens); reload or delete from the History view

### Not yet built (from v2.0)
- Harvest filter tabs (All / Strong HV / New to graph) and "Add starred → Graph"
- AI dictionary fallback for tokens not in the DB
- Text difficulty scorer banner; sentence-level grammar notes, register detection, Hán-Việt drift notes

---

## Feature 4: Saved Decks & Collections (P0) — ✅ Shipped

**As built:**
- **ZH — HSK levels:** HSK 1–7 (7 = levels 7–9 combined), paginated 50 per page, frequency-ordered, with **memorized** check-off and progress bars
- **KR — TOPIK bands:** Beginner, Intermediate, Advanced, mixing Sino-Korean and native words, with memorized progress (kept separate from HSK progress)
- **Topic collections:** Nature, Body, City, Emotions, Time, Family, Learning, Travel, Food, Business, Strong HV Cognates, Popular Song Vocab. KR mode shows Sino-Korean share instead of HV resonance
- **My Collections:** create / delete named decks; add from the Reader harvest panel
- **Bookmarks:** characters and words from any card or sheet
- **Daily Practice banner** and **Practice Reading** entry (Feature 8)
- Desktop web: master–detail layout (deck list + deck contents)

### Not yet built (from v2.0)
- Anki `.apkg` and CSV export
- Rename collections; profile stats header

---

## Feature 5: AI Layer — ✅ Partially shipped

**Providers (user-configurable in Settings):** Claude Haiku, Gemini Flash, GPT-4o mini, or any OpenAI-compatible custom endpoint. Keys are kept in secure storage (Android Keystore / iOS Keychain). All responses are cached in `ai_cache`.

| Capability | Status |
| :--- | :--- |
| Chiết Tự etymology story for characters without a bundled story | ✅ Shipped, cached |
| Reader natural translation | ✅ Shipped, cached |
| Word relations (synonyms, antonyms, example sentences) for words missing curated data | ✅ Shipped, cached |
| **Practice-reading story** woven from the learner's bookmarked + memorized words, opened in the Reader | ✅ Shipped |
| AI dictionary fallback (unknown words) | ⏳ Not built |
| Text difficulty scorer | ⏳ Not built |
| Personalised graph suggestions (P2) | ⏳ Not built |
| Conversational Chiết Tự explainer (P2) | ⏳ Not built |

Offline behaviour: cached AI content is always available; uncached stories show a "Generate" state; translation falls back to the word-by-word gloss.

---

## Feature 6: Sino-Korean Hanja Expansion Engine — ✅ Shipped (was P2)

- **Korean word card:** large Hangul, romaja, definition, TOPIK and part-of-speech badges, bookmark, 🔊, ✎
- **Hanja root row** — tappable Hanja chips that jump to the Chinese card
- **Hanja analysis panel** — per-Hanja tiles with Hangul syllable, Hán-Việt, pinyin, meaning and components (e.g. 학교 → 學 HỌC + 校 HIỆU)
- **Korean compounds panel** — related Sino-Korean words sharing a Hanja
- **Origin tagging** — Sino-Korean (한자어) vs native Korean (순우리말), with a verified flag for Hanja mappings
- **Korean graph** and **Korean Reader** (see Features 2 and 3)

### Not yet built
- Side-by-side comparative mode (Chinese 城市 vs Korean 都市 / 도시) and a trilingual ZH / KR / VI view
- MeCab-ko tokenizer (current segmentation is dictionary longest-match)

**Known data issues:** some native Korean words carry wrong Hanja (e.g. 신발 "shoes" mapped to 晨勃), and Reader particles such as 다 / 은 can match unrelated Hanja. These need curation fixes.

---

## Feature 7: Pronunciation — Device Text-to-Speech (P1) — ✅ Built, in testing

- 🔊 **Speak button** on the character card (next to pinyin), every word sheet (left of ✎), the Korean word card and Reader tokens; pulses while speaking
- Uses the **device's own voices**: Android TTS engine (Google TTS) via `flutter_tts`; on web the browser's `speechSynthesis` directly. Chinese = `zh-CN`, Korean = `ko-KR`
- Free, no server, works offline on Android. If no voice is installed for the language the user gets a localised "install a voice in system speech settings" message
- Shared speed setting (0.6 / 0.8 / 1×), persisted
- Passage read-aloud in the Reader (Feature 3)
- **Limits:** voice quality depends on the device/browser (Edge "Natural" voices and Google TTS sound best); single polyphonic characters (行, 长) use the engine's default reading; no background / lock-screen playback
- **Future:** a cloud neural voice or pre-recorded audio can replace the engine behind the same `TtsService` API

---

## Feature 8: Practice (P1) — ✅ Shipped

- **Daily Practice (handwriting quiz):** 10 random words for the current mode; the prompt shows meaning + reading, the learner writes on a finger-paint canvas; **Reveal** shows a tracing guide; Try again / Next / Got it; missed words get a retry round; score summary at the end
- **Single-word practice:** the ✎ button on any card or sheet opens the same canvas for that word
- **Practice Reading:** AI writes a short story from the learner's bookmarked and memorized words; "Read it" annotates it straight into the Reader (where it can be read aloud)

---

## Feature 9: Daily Word Notification (P1) — ✅ Shipped (Android)

- One word-of-the-day notification per day at a configurable time, plus optional one on app open
- Mode-aware (Chinese word in ZH mode; verified Korean word in KR mode) with rotating encouraging taglines
- Tapping switches to the right mode and opens the card or word sheet
- Enable / disable and time in Settings

---

## Feature 10: Web App (P1) — 🟡 Preview

- **Same Flutter codebase**, built for the browser. Database runs on Drift / SQLite **WASM** stored in the browser's OPFS (downloaded once as a ~31 MB gzip on first visit; needs COOP/COEP headers)
- **Real, shareable URLs:** `/c/月` (character), `/w/从今以后` (word), `/graph/月`, `/am/nhật` (Hán-Việt sound), `/reader`, `/decks`, `/kr/…`; browser Back / Forward work; **copy-link** buttons on cards and side panels
- **Responsive layout:** phone width keeps the mobile UI; medium width adds a navigation rail; **desktop (≥ 1100 px) shows a two-pane Explore view** (graph + card side by side), side panels instead of bottom sheets, an inline Reader word panel and Decks master–detail
- Keyboard: `/` or ⌘K / Ctrl+K focuses search
- Graph PNG download; installable from the browser (web manifest)
- Hosting: Firebase Hosting (`sinosphere-learn`); preview channel for testing, live deploy only after sign-off

---

## Feature 11: Discovery & Delight (P1) — ✅ Shipped

- **Character of the day** on the home route, drawn from a curated daily pool, with a badge on its card
- **Browse by Hán-Việt sound:** tap a card's Hán-Việt reading to list every character read that way (`/am/<sound>`), with the same syllable in other tones and rare / traditional forms folded away
- **"Sounds like" ring** and **sound families** in the graph (pinyin-based)
- **Constellation glow** for known words (Feature 2)
- **Coach-mark tours** for the Dict card, graph and settings (replayable from Settings)
- **Onboarding:** app-language picker (Tiếng Việt / English) on first launch

---

## Feature 12: App Language & Localization (P0) — ✅ Shipped

- Full UI in **English and Vietnamese**, switchable any time in Settings (Flutter `gen-l10n`, `app_en.arb` / `app_vi.arb`)
- Curated Vietnamese dictionary content ships as sidecar JSON (`compound_curation.json`, `char_definitions.json`, `component_curation.json`, `story_overrides.json`), versioned and applied once per version

---

# 5. Data Architecture

## 5.1 Word Selection Policy

| Source | Count | Criteria |
| :--- | :--- | :--- |
| HSK 1–9 | ~11,000 | Non-negotiable backbone |
| High Hán-Việt Cognates (non-HSK) | ~3,000–5,000 | `hanviet_resonance = high`, living in modern Vietnamese |
| High-frequency non-HSK | ~2,000–3,000 | Subtitles/news corpora, colloquial usage |
| AI-generated (user cache) | Unbounded | Per-user, cached locally on first lookup |

**As built (v1.0.3):** 119,449 compound words · 9,565 characters (94% with Hán-Việt, 100% with stroke counts) · 10,957 HSK-tagged words · ~6,500+ characters with etymology stories (100% HSK 1–4) · Korean vocabulary from NIKL / TOPIK lists in `korean_words` plus Korean columns on `compound_words`. Bundled DB ≈ 83–94 MB.

**Exclusions:** Highly literary Classical Chinese with no living Vietnamese cognate; technical jargon without HV resonance; proper nouns; HSK words that are purely grammatical particles with no semantic content.

## 5.2 `hanviet_resonance` Field

| Value | Meaning |
| :--- | :--- |
| `high` | Reading is identical or near-identical to modern Vietnamese; meaning preserved. User recognises instantly |
| `medium` | Reading exists but meaning has drifted, or it's formal/literary register (known passively) |
| `low` | Hán-Việt reading exists but is archaic, rarely used in spoken Vietnamese |
| `none` | Native Chinese compound with no meaningful Sino-Vietnamese equivalent |

## 5.3 Relational Schema (SQLite)

The v2.0 schema below is the core and is in production. **Additions since v2.0:**
- `characters`: `decomposition`, `radical` columns
- `character_components`: `position`
- `compound_words`: Korean columns — `romaja`, `topik_level`, `is_sino_korean`, `kr_verified`, `pos`, `kr_synonyms`, `kr_antonyms`, `kr_example`, `topik_in_source`
- New table `korean_words` (native Korean vocabulary: `hangul`, `romaja`, `english_def`, `topik_level`, `pos`, `frequency_rank`, `nikl_level`, synonyms / antonyms / example)
- `user_collections` reserved IDs: `bookmarks`, `memorized`
- FTS5 virtual table `words_fts` over `simplified`, `han_viet`, `pinyin`, `english_def` (LIKE fallback where FTS5 is unavailable)

```sql
CREATE TABLE components (
    id TEXT PRIMARY KEY,
    symbol TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    han_viet TEXT NOT NULL,
    english_def TEXT NOT NULL,
    stroke_count INTEGER NOT NULL
);

CREATE TABLE characters (
    id TEXT PRIMARY KEY,
    symbol TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    hangul TEXT,
    han_viet TEXT NOT NULL,
    english_def TEXT NOT NULL,
    etymology_story TEXT,        -- hand-written or AI-generated, cached
    hsk_level INTEGER,
    jp_onyomi TEXT,
    stroke_count INTEGER
);

CREATE TABLE character_components (
    character_id TEXT NOT NULL,
    component_id TEXT NOT NULL,
    component_type TEXT CHECK(component_type IN ('semantic', 'phonetic', 'iconic')),
    PRIMARY KEY (character_id, component_id),
    FOREIGN KEY (character_id) REFERENCES characters(id),
    FOREIGN KEY (component_id) REFERENCES components(id)
);

CREATE TABLE compound_words (
    id TEXT PRIMARY KEY,
    simplified TEXT NOT NULL,
    traditional TEXT,
    pinyin TEXT NOT NULL,
    hangul TEXT,
    han_viet TEXT NOT NULL,
    han_viet_resonance TEXT DEFAULT 'medium'
        CHECK(han_viet_resonance IN ('high', 'medium', 'low', 'none')),
    vietnamese_note TEXT,        -- colloquial VN equivalent where meaning has drifted
    english_def TEXT NOT NULL,
    hsk_level INTEGER,           -- NULL if non-HSK
    frequency_rank INTEGER,      -- corpus rank; lower = more common
    origin_type TEXT DEFAULT 'sino_chinese'
        CHECK(origin_type IN ('sino_chinese', 'sino_korean', 'native_korean')),
    is_cognate_anchor INTEGER DEFAULT 0,  -- manually curated high-value teaching words
    ai_generated INTEGER DEFAULT 0        -- 1 if sourced from AI fallback cache
);

CREATE TABLE word_characters (
    word_id TEXT NOT NULL,
    character_id TEXT NOT NULL,
    position INTEGER NOT NULL,
    PRIMARY KEY (word_id, character_id, position),
    FOREIGN KEY (word_id) REFERENCES compound_words(id),
    FOREIGN KEY (character_id) REFERENCES characters(id)
);

CREATE TABLE user_collections (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    icon TEXT,
    created_at INTEGER NOT NULL
);

CREATE TABLE user_collection_words (
    collection_id TEXT NOT NULL,
    word_id TEXT NOT NULL,
    added_at INTEGER NOT NULL,
    PRIMARY KEY (collection_id, word_id)
);

CREATE TABLE reading_history (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    raw_text TEXT NOT NULL,
    token_json TEXT NOT NULL,    -- serialized token array with annotations
    created_at INTEGER NOT NULL
);

CREATE TABLE ai_cache (
    query TEXT PRIMARY KEY,      -- the Chinese word/character queried
    response_json TEXT NOT NULL, -- full structured AI response
    cached_at INTEGER NOT NULL
);
```

---

# 6. Technical Stack (as built)

| Domain | Technology | Notes |
| :--- | :--- | :--- |
| Framework | **Flutter (Dart)** | One codebase for Android, web (and iOS later) |
| State | Riverpod 3 | `Notifier` / `AsyncNotifier` providers |
| Routing | `MaterialApp.router` (web) | Real URLs, back/forward; phone keeps tab navigation |
| Graph canvas | `CustomPainter` + `InteractiveViewer` | No third-party graph library |
| Local database | SQLite via **Drift** | Native: bundled asset copied on first launch. Web: sqlite3 WASM in OPFS |
| Search | FTS5 + LIKE fallback | 350 ms debounce |
| Chinese / Korean segmentation | Dictionary greedy longest-match in an isolate | Replaces planned Jieba / MeCab-ko FFI |
| OCR | Google ML Kit text recognition (on-device) | Chinese and Korean scripts |
| Text-to-speech | `flutter_tts` (Android) · Web Speech API (web) | Device voices, `zh-CN` / `ko-KR` |
| AI | Claude Haiku · Gemini Flash · GPT-4o mini · custom OpenAI-compatible | User-provided key, secure storage |
| AI caching | SQLite `ai_cache` | Every response cached permanently |
| Notifications | `flutter_local_notifications` + timezone | Daily word (Android) |
| Localization | Flutter `gen-l10n` (EN / VI) | |
| Web hosting | Firebase Hosting | COOP/COEP headers, gzip DB download |
| Data sources | Unihan, CC-CEDICT, MakeMeHanzi, HSK 3.0, Thiều Chửu, Trần Văn Chánh, Subtlex-CH, NIKL / TOPIK | Pre-processed by `pipeline/` scripts + curation workbooks |

---

# 7. Navigation & Screen Structure (as built)

```
[ Sinosphere — top bar: wordmark · settings · ZH/KR pill ]
│   Phone: bottom tabs  ·  Web medium: nav rail  ·  Web desktop: rail + two-pane Explore
│
├── 1. Dict (Tra từ)                      /c/<char>  /w/<word>  /am/<sound>  /kr/…
│     ├── Search (char / pinyin / Hán-Việt / English; KR: hangul / romaja / English)
│     ├── ZH Character Card: hero (pinyin 🔊, HSK, bookmark, link, ✎) · cognate strip
│     │     · definition · How it's built + Explore Component Graph · memory trick
│     │     · frequent compounds → word sheet (🔊 ✎, relations, examples)
│     ├── KR Word Card: hangul, romaja, TOPIK/POS, 🔊 ✎ · Hanja analysis · KR compounds
│     └── Browse by Hán-Việt sound sheet
│
├── 2. Graph (Sơ đồ)                      /graph/<char>
│     ├── Legend · Sounds like toggle · focal pill · 214-radical picker
│     ├── Canvas: focal · components · siblings · compounds · sounds-like · constellation
│     ├── Word sheet / side panel · PNG download (web)
│     └── KR: pivot graph with Focus Lens
│
├── 3. Reader (Đọc)                       /reader
│     ├── Samples · Paste · From image (OCR) · PY / HV / Highlight toggles · History
│     ├── Annotated passage card: ▶ read aloud · speed · sentence highlight
│     ├── Token sheet / desktop inline panel (🔊 ✎ bookmark)
│     ├── Save to Decks (harvest) · Translation card
│
├── 4. Decks (Bộ từ)                      /decks
│     ├── Daily Practice banner · Practice Reading
│     ├── HSK 1–7 (ZH) / TOPIK bands (KR) with memorized progress
│     ├── Topic collections · My collections · Bookmarks
│     └── Desktop: master–detail
│
└── Settings
      ├── App language (EN / VI) · dark mode
      ├── AI provider + key · notification time / on-open
      └── Replay guided tour
```

---

# 8. Non-Functional Requirements

1. **Search latency:** Dictionary queries must complete in under **50ms** (SQLite indexed on simplified, pinyin, han_viet, english)
2. **Graph performance:** Node interactions and animations must maintain **60fps** for up to 150 simultaneously rendered nodes
3. **AI latency:** First-time AI requests should return in under **3 seconds** on a standard connection; cached results are instant
4. **Offline capability:** Search, graph, Reader (DB words), decks, practice and Android pronunciation work 100% offline. AI features degrade gracefully
5. **DB size:** Seeded SQLite database under **150MB** installed; web download ≤ ~35 MB compressed
6. **RAM:** Peak usage under **200MB** during graph animation
7. **Accessibility:** Light and Dark themes; dynamic font scaling for CJK and Hangul; key text (e.g. Hán-Việt readings) must not wrap awkwardly at large font scales
8. **Web:** first visit downloads the DB once with progress; later visits open from OPFS. The phone-width web UI must match the Android UI

---

# 9. Development Roadmap

| Phase | Scope | Status |
| :--- | :--- | :--- |
| 0 — Data pipeline | Merge sources, resonance scoring, compound HV, HSK tags | ✅ Done |
| 1 — Core shell & Dict card | Search, card, AI stories, bookmarks, themes | ✅ Done |
| 2 — Graph | Custom canvas, 214 radicals, deep link from card | ✅ Done (filter toggle + user-grown graph open) |
| 3 — Smart Reader + AI | Segmentation, PY/HV, history, harvest, translation, OCR | ✅ Done (AI fallback, difficulty scorer, grammar notes open) |
| 4 — Decks | HSK / topic / custom decks, memorized progress | ✅ Done (Anki / CSV export open) |
| 5 — Polish & ship | Onboarding, coach marks, notifications, practice, Play Store | ✅ Android 1.0.3 |
| 7 — Sino-Korean | KR mode: card, Hanja analysis, graph, Reader, TOPIK | ✅ Done (comparative view, MeCab-ko open) |
| 5b — Localization | EN / VI app language, curated VI data | ✅ Done (Dec 2026) |
| 8 — Web | WASM DB, URLs, responsive desktop layout, Firebase Hosting | 🟡 Preview (Dec 2026) |
| 9 — Pronunciation | Device TTS for words + Reader read-aloud | 🟡 Built, testing on Android (Dec 2026) |
| 6 — AI intelligence | Personalised suggestions, conversational explainer | ⏳ Planned |

**Next candidates (discovery-first):** *Cognate Hunt* and *Trilingual Similarity Score* (specified in `PHASE5_PLAN.md`), hover previews and side-by-side compare on web, trilingual ZH / KR / VI view, deck export (CSV / Anki), Korean Hanja data clean-up, iOS release.

---

# 10. AI Integration Summary

| Feature | Trigger | Model | Caching | Status |
| :--- | :--- | :--- | :--- | :--- |
| Chiết Tự story | Card view, no bundled story | User's provider | `ai_cache` | ✅ |
| Reader translation | User taps Translate | User's provider | `ai_cache` | ✅ |
| Word relations (synonyms / antonyms / examples) | Word sheet without curated data | User's provider | `ai_cache` | ✅ |
| Practice-reading story | Decks → Practice Reading | User's provider | Session | ✅ |
| Dictionary fallback | Word not in DB | — | `ai_cache` | ⏳ |
| Text difficulty scorer | Before annotation | — | Session | ⏳ |
| Sentence grammar notes | Tap word in Reader | — | Session | ⏳ |
| Personalised suggestions | Background, weekly | — | SQLite | ⏳ |
| Conversational explainer | User-initiated chat | — | None | ⏳ |

**Offline degradation policy:**
- Chiết Tự stories: blank story section with a "Generate" action (requires connection)
- Translation: word-by-word gloss
- All previously cached AI responses: always available offline

---

# 11. Success Metrics

| Metric | Target |
| :--- | :--- |
| D7 retention | > 40% |
| Avg session length | > 8 minutes |
| Words bookmarked / memorized per session | > 3 |
| Reader sessions per week per active user | > 2 |
| Pronunciation plays per active user per week | > 10 |
| Web: share-link opens (`/c`, `/w`) per week | Track baseline |
| AI cache hit rate (after 30 days) | > 70% |
| Search query latency (p95) | < 50ms |
| Graph render latency (150 nodes) | < 16ms (60fps) |
| Play Store rating | ≥ 4.5 |
