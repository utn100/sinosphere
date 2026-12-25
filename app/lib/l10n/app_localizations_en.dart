// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get breakdownPill => 'Breakdown';

  @override
  String get coachBookmarkBody =>
      'Tap the bookmark to add this character to your collection. Find it later in the Decks tab.';

  @override
  String get coachBookmarkTitle => 'Save to your deck';

  @override
  String get coachComponentBody =>
      'Each picture tile is a building block of the character. Tap a part\'s tile to open its dictionary card.';

  @override
  String get coachComponentTitle => 'How it\'s built';

  @override
  String get coachGraphCanvasBody =>
      'Tap a node to expand its siblings or compounds. Long-press for a quick gloss. Pinch to zoom, drag to pan.';

  @override
  String get coachGraphCanvasTitle => 'Explore the network';

  @override
  String get coachGraphNavBody =>
      'Tap the Graph tab to explore a 3-tier radical network. See how characters share roots across Chinese, Korean, and Vietnamese.';

  @override
  String get coachGraphNavTitle => 'The Graph — heart of the app';

  @override
  String get coachGraphRadicalBody =>
      'Tap to expand the radical picker and jump to any root character. The pill shows the active radical and its reading.';

  @override
  String get coachGraphRadicalTitle => 'Browse by radical';

  @override
  String get coachGraphSearchBody =>
      'Type any character or word to jump to it in the network. The focal node updates instantly.';

  @override
  String get coachGraphSearchTitle => 'Search the graph';

  @override
  String get coachModeBody =>
      'Tap ZH for Chinese or KR for Korean. Each mode has its own readings, decks, and word graph.';

  @override
  String get coachModeTitle => 'Switch language mode';

  @override
  String get coachNodeComponentBody =>
      'These are its building blocks. Tap a component to expand its own radical family.';

  @override
  String get coachNodeComponentTitle => 'Component radicals';

  @override
  String get coachNodeCompoundBody =>
      'These are words that use this character. Tap to see the full definition.';

  @override
  String get coachNodeCompoundTitle => 'Compound words';

  @override
  String get coachNodeFocalBody =>
      'This is the character you\'re exploring. Tap it to open its Dict card.';

  @override
  String get coachNodeFocalTitle => 'Focal character';

  @override
  String get coachNodeSiblingBody =>
      'These share the same root radical. Tap one to pivot the whole graph around it.';

  @override
  String get coachNodeSiblingTitle => 'Sibling characters';

  @override
  String get coachSearchBody =>
      'Search by character (大), pinyin (dà), Hán-Việt (ĐẠI), or English meaning.';

  @override
  String get coachSearchTitle => 'Search anything';

  @override
  String get coachSettingsBody =>
      'Change theme, notification time, and re-view this guide any time from the Settings screen.';

  @override
  String get coachSettingsTitle => 'Settings & preferences';

  @override
  String get coachSkip => 'SKIP';

  @override
  String get coachTapToContinue => 'Tap anywhere to continue';

  @override
  String get collectionsAllMemorisedPage => 'All words on this page memorized!';

  @override
  String get collectionsAllMemorized => 'All words memorized! 🎉';

  @override
  String get collectionsCancel => 'Cancel';

  @override
  String get collectionsCreate => 'Create';

  @override
  String get collectionsDailyPractice => 'Daily Practice';

  @override
  String get collectionsDailyPracticeSub => 'Practice writing 10 random words';

  @override
  String get collectionsEmptyDeck => 'No words in this deck yet.';

  @override
  String get collectionsExploreHanjaGraph => 'Explore Hanja Graph';

  @override
  String get collectionsHsk1Desc => 'Core basics';

  @override
  String get collectionsHsk2Desc => 'Everyday use';

  @override
  String get collectionsHsk3Desc => 'Conversational';

  @override
  String get collectionsHsk4Desc => 'Upper intermediate';

  @override
  String get collectionsHsk5Desc => 'Advanced';

  @override
  String get collectionsHsk6Desc => 'Mastery';

  @override
  String get collectionsHsk7Desc => 'Professional';

  @override
  String get collectionsHskLevels => 'HSK Levels';

  @override
  String get collectionsHvResonance => 'Curated by Hán-Việt resonance';

  @override
  String get collectionsLoadError => 'Load error';

  @override
  String collectionsMemorisedOnPage(int count) {
    return 'Memorized on this page: $count';
  }

  @override
  String get collectionsMemorizedName => 'Memorized';

  @override
  String get collectionsMixedHv => 'Mixed HV';

  @override
  String get collectionsMyCollections => 'My Collections';

  @override
  String get collectionsNameHint => 'Collection name';

  @override
  String get collectionsNew => 'New';

  @override
  String get collectionsNewCollection => 'New Collection';

  @override
  String get collectionsNext => 'Next →';

  @override
  String get collectionsNoBookmarks => 'No bookmarks yet.';

  @override
  String get collectionsNoCustom => 'No custom collections yet.';

  @override
  String get collectionsNoMemorized => 'No memorized words yet.';

  @override
  String get collectionsNoWordsFound => 'No words found';

  @override
  String get collectionsOneWord => '1 word';

  @override
  String get collectionsOpenPivot => 'Open Pivot network';

  @override
  String collectionsPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get collectionsPracticeReading => 'Practice Reading';

  @override
  String get collectionsPracticeReadingSub => 'AI story from your saved words';

  @override
  String get collectionsPrev => '← Prev';

  @override
  String get collectionsRecentlyBookmarked => 'Recently Bookmarked';

  @override
  String get collectionsReset => 'Reset';

  @override
  String get collectionsResetBody =>
      'All checked-off words will be restored to this list.';

  @override
  String collectionsResetCount(int count) {
    return 'Reset ($count)';
  }

  @override
  String get collectionsResetTitle => 'Reset memorized?';

  @override
  String get collectionsRetry => 'Retry';

  @override
  String get collectionsSinoKorean => '% Sino-Korean';

  @override
  String get collectionsStrongHv => 'Strong HV';

  @override
  String get collectionsTapChar =>
      'Tap any character above to open its dictionary card';

  @override
  String get collectionsTitle => 'Decks & Collections';

  @override
  String get collectionsTopicBody => 'Body & Mind';

  @override
  String get collectionsTopicBusiness => 'Business & Economy';

  @override
  String get collectionsTopicCity => 'City & Places';

  @override
  String get collectionsTopicCognates => 'Strong HV Cognates';

  @override
  String get collectionsTopicCollections => 'Topic Collections';

  @override
  String get collectionsTopicEmotions => 'Emotions & Character';

  @override
  String get collectionsTopicFamily => 'Family & Society';

  @override
  String get collectionsTopicFood => 'Food & Drink';

  @override
  String get collectionsTopicLearning => 'Learning & Knowledge';

  @override
  String get collectionsTopicNature => 'Nature & Cosmos';

  @override
  String get collectionsTopicSongs => 'Popular Song Vocab';

  @override
  String get collectionsTopicTime => 'Time & History';

  @override
  String get collectionsTopicTravel => 'Travel & Transport';

  @override
  String get collectionsTopikADesc => 'Beginner';

  @override
  String get collectionsTopikBDesc => 'Intermediate';

  @override
  String get collectionsTopikCDesc => 'Advanced';

  @override
  String get collectionsTopikLevels => 'TOPIK Levels';

  @override
  String collectionsTopikProgress(String band) {
    return 'TOPIK $band progress';
  }

  @override
  String collectionsWordsCount(int count) {
    return '$count words';
  }

  @override
  String collectionsWordsTotal(String count) {
    return '$count words total';
  }

  @override
  String get dictAntonyms => 'Antonyms';

  @override
  String dictBackTo(String symbol) {
    return 'Back to $symbol';
  }

  @override
  String get dictBookmark => 'Bookmark';

  @override
  String get dictBookmarked => 'Bookmarked';

  @override
  String get dictCharNotFound => 'Character not found';

  @override
  String dictCopiedToClipboard(String text) {
    return '\"$text\" copied to clipboard';
  }

  @override
  String get dictErrorLoadingCharacter => 'Error loading character';

  @override
  String get dictExample => 'Example';

  @override
  String get dictExamples => 'Examples';

  @override
  String get dictExploreComponentGraph => 'Explore Component Graph';

  @override
  String get dictExploreHanjaGraph => 'Explore Hanja Graph';

  @override
  String get dictFrequentCompounds => 'FREQUENT COMPOUNDS';

  @override
  String get dictHanjaAnalysis => 'HANJA ANALYSIS';

  @override
  String get dictKoreanCompounds => 'KOREAN COMPOUNDS';

  @override
  String get dictKrSearchExample => 'e.g. 학교 · hak-gyo · school';

  @override
  String get dictPhoneticShort => 'phon.';

  @override
  String dictPivotNetwork(String hangul, String hanja) {
    return 'Pivot network — $hangul · $hanja';
  }

  @override
  String dictRadicalNetwork(String symbol, String hanViet) {
    return '3-tier radical network — $symbol · $hanViet';
  }

  @override
  String get dictSearchHintKr => 'Search: 학교 / hak-gyo / school...';

  @override
  String get dictSearchHintZh => 'Search: 晨 / chén / morning / THẦN...';

  @override
  String get dictSearchKoreanWords => 'Search Korean words above';

  @override
  String get dictSemanticShort => 'sem.';

  @override
  String get dictSynonyms => 'Synonyms';

  @override
  String get dictTapCharHint =>
      'Tap any character above to open its dictionary card';

  @override
  String get dictTapHanjaHint =>
      'Tap a Hanja character above to explore its Chinese etymology';

  @override
  String get dictWordRelations => 'WORD RELATIONS';

  @override
  String dictWordsCount(int count) {
    return '$count words';
  }

  @override
  String get generateWithAi => 'Generate with AI';

  @override
  String get generatingStory => 'Generating memory trick…';

  @override
  String get graphActionDict => 'Dict';

  @override
  String get graphActionGraph => 'Graph';

  @override
  String get graphBrowsePivots => 'Browse Sino-Korean pivots below:';

  @override
  String get graphClear => 'Clear';

  @override
  String get graphCollapse => 'Collapse';

  @override
  String graphConjFullForm(String stem, String form) {
    return 'Full form: $stem + conjugation ending → $form';
  }

  @override
  String get graphConjHint => 'Tap a cell to see the breakdown';

  @override
  String graphConjStem(String stem) {
    return 'Stem: $stem-';
  }

  @override
  String get graphExploring => 'Exploring: ';

  @override
  String get graphFocusLens => 'Focus Lens';

  @override
  String get graphFormalityCasual => 'Casual';

  @override
  String get graphFormalityFormal => 'Formal';

  @override
  String get graphFormalityPolite => 'Polite';

  @override
  String get graphHintBar =>
      'Tap component → expand siblings  ·  Tap character → show words  ·  Long-press character → Dict card  ·  Tap focal → Dict card';

  @override
  String get graphInspectHint =>
      'Tap a node to inspect · KR nodes right · ZH nodes left';

  @override
  String get graphKrSearchHint => 'Search: 학교 / 전화 / school...';

  @override
  String get graphLegendPhonetic => 'Phonetic';

  @override
  String get graphLegendPictographic => 'Pictographic';

  @override
  String get graphLegendRelated => 'Related';

  @override
  String get graphLegendSemantic => 'Semantic';

  @override
  String get graphLongPressTip =>
      'Tip: long-press a character node to open its Dict card';

  @override
  String get graphNativeKoreanWord =>
      ' is a native Korean word — no Hanja pivot graph available.';

  @override
  String get graphNoPivotData => 'No data for this pivot';

  @override
  String get graphNoRelated => 'No related words found';

  @override
  String get graphNodeLess => 'less';

  @override
  String get graphNodeMore => 'more';

  @override
  String get graphNothingSoundsLike => 'Nothing sounds like this character';

  @override
  String get graphPivotError => 'Error';

  @override
  String get graphRelatedError => 'Error loading related words';

  @override
  String get graphRelatedWords => 'RELATED WORDS';

  @override
  String get graphSelectRadical => 'SELECT A ROOT RADICAL (BỘ THỦ)';

  @override
  String graphShowAll(int count) {
    return 'All $count';
  }

  @override
  String graphSoundSummary(String anchor, int count) {
    return '$anchor · $count same sound';
  }

  @override
  String get graphSoundsLike => 'Sounds like';

  @override
  String get graphStemDo => 'do';

  @override
  String get graphStemEat => 'eat';

  @override
  String get graphStemGo => 'go';

  @override
  String get graphStemLearn => 'learn';

  @override
  String get graphTapAnyChar => 'Tap any character to open its dictionary card';

  @override
  String get graphTapNodeTip =>
      'Tap a node to expand it. Components drill into radicals · Siblings share the same root · Compounds show word meanings.';

  @override
  String get graphTenseFuture => 'Future';

  @override
  String get graphTensePast => 'Past';

  @override
  String get graphTensePresent => 'Present';

  @override
  String get heroHanViet => 'Hán-Việt';

  @override
  String get heroKrHanja => 'KR Hanja';

  @override
  String get heroPinyinLabel => 'Pinyin';

  @override
  String get heroStrokes => 'Strokes';

  @override
  String get howItsBuilt => 'HOW IT\'S BUILT';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get lookUpOnGoogle => 'Look up on Google';

  @override
  String get memoryTrick => 'Memory trick';

  @override
  String get noComponentData => 'No component data available';

  @override
  String get noPictureYet => 'no picture yet';

  @override
  String get noStoryYet => 'No memory trick yet.';

  @override
  String get notifChannelDescription => 'Daily vocabulary word';

  @override
  String get notifChannelName => 'Daily Word';

  @override
  String get notifTaglineDailyWordHere => 'Your daily word is here 🌟';

  @override
  String get notifTaglineKeepGoing => 'Let\'s learn one more new word today 🔥';

  @override
  String get notifTaglineTimeToLearn => 'Time to learn a new word! 🌱';

  @override
  String get notifTaglineTodaysWord => 'Today\'s word ✨';

  @override
  String get notifTaglineWordOfDay => 'Word of the day 📚';

  @override
  String get pasteStoryField => 'Paste the story here…';

  @override
  String get pasteStoryHint => 'Copy from Google results and paste below';

  @override
  String pasteStoryTitle(String symbol) {
    return 'Paste story for $symbol';
  }

  @override
  String get practiceAgain => 'Practice again';

  @override
  String get practiceClear => 'Clear';

  @override
  String get practiceDailyTitle => 'Daily Practice';

  @override
  String get practiceDone => 'Done';

  @override
  String get practiceGotIt => 'Got it';

  @override
  String get practiceHide => 'Hide';

  @override
  String get practiceNext => 'Next';

  @override
  String get practiceNoWords =>
      'No words to practice yet.\nBookmark some words first!';

  @override
  String practicePercentCorrect(int percent) {
    return '$percent% correct';
  }

  @override
  String practiceProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get practiceReadingConfigureAi =>
      'Configure AI in Settings to generate practice stories →';

  @override
  String get practiceReadingEmptyPool =>
      'Bookmark or mark some words as memorized first, then come back to generate a story from them.';

  @override
  String get practiceReadingFailed =>
      'Story generation failed. Check your connection or API key.';

  @override
  String get practiceReadingGenerate => 'Generate story';

  @override
  String get practiceReadingIntro =>
      'A short story woven from the words you\'ve bookmarked and memorized — read it to practice in context.';

  @override
  String get practiceReadingOpenReader => 'Read it (annotate & open Reader)';

  @override
  String get practiceReadingRegenerate => 'Regenerate';

  @override
  String get practiceReadingRetry => 'Retry';

  @override
  String get practiceReadingStoryTitle => 'Practice story';

  @override
  String get practiceReadingTitle => 'Practice Reading';

  @override
  String practiceReadingWordsReady(int count) {
    return '$count words ready';
  }

  @override
  String get practiceReadingWriting => 'Writing your story…';

  @override
  String practiceRetryProgress(int current, int total) {
    return 'Retry $current of $total';
  }

  @override
  String get practiceRetryRound => 'Retry Round';

  @override
  String get practiceReveal => 'Reveal';

  @override
  String get practiceTryAgain => 'Try again';

  @override
  String readerAddStarred(int count) {
    return 'Add $count starred → Bookmarks';
  }

  @override
  String readerAddedToDeck(int count) {
    return 'Added $count words to deck';
  }

  @override
  String get readerAiTranslation => 'AI Translation';

  @override
  String get readerAnalyzeButton => 'Analyze · Extract Vocabulary';

  @override
  String get readerAnalyzing => 'Analyzing…';

  @override
  String get readerAnnotateButton => 'Annotate · Extract Vocabulary';

  @override
  String get readerAnnotatedBadge => 'Annotated';

  @override
  String get readerAnnotating => 'Annotating…';

  @override
  String get readerCancel => 'Cancel';

  @override
  String get readerConfigureAi => 'Configure AI in Settings to translate →';

  @override
  String get readerCreate => 'Create';

  @override
  String readerCreateDeckCount(int count) {
    return 'Create new deck ($count words)';
  }

  @override
  String get readerCreateNewDeck => 'Create new deck…';

  @override
  String get readerDeckNameHint => 'Deck name';

  @override
  String get readerDelete => 'Delete';

  @override
  String readerDeleteEntryBody(String title) {
    return 'Remove \"$title\" from history?';
  }

  @override
  String get readerDeleteEntryTitle => 'Delete entry?';

  @override
  String get readerExistingDecks => 'EXISTING DECKS';

  @override
  String get readerExtracting => 'Extracting…';

  @override
  String get readerFromImage => 'From image';

  @override
  String get readerHanjaLabel => 'Hanja';

  @override
  String get readerHarvestTitle => 'VOCABULARY HARVEST';

  @override
  String get readerHighlight => 'Highlight';

  @override
  String get readerHighlightOn => 'Highlight On';

  @override
  String get readerHintPasteKr => 'Paste Korean text here…';

  @override
  String get readerHintPasteZh => 'Paste Chinese text here…';

  @override
  String get readerHistoryEmpty => 'No reading history yet.';

  @override
  String get readerHistoryTitle => 'READING HISTORY';

  @override
  String readerImageError(String error) {
    return 'Could not read image: $error';
  }

  @override
  String get readerNewDeck => 'New Deck';

  @override
  String get readerNoKrText => 'No Korean text found in image';

  @override
  String get readerNoZhText => 'No Chinese text found in image';

  @override
  String get readerPasteText => 'Paste text';

  @override
  String get readerPickCamera => 'Take a photo';

  @override
  String get readerPickGallery => 'Choose from gallery';

  @override
  String get readerRetryTranslation => 'Retry translation';

  @override
  String get readerSamples => 'SAMPLES';

  @override
  String get readerSaveToDeck => 'Save to Deck';

  @override
  String get readerSaveToDecks => 'Save to Decks';

  @override
  String get readerSavedAuto => 'Saved to history automatically';

  @override
  String get readerSubtitleKr => 'Tap words to extract vocabulary';

  @override
  String get readerSubtitleZh => 'Interlinear Hán-Việt annotation';

  @override
  String get readerTapCharHint =>
      'Tap any character above to open its dictionary card';

  @override
  String get readerTapHanjaHint =>
      'Tap a Hanja character above to open its Chinese dictionary';

  @override
  String get readerTapHint =>
      'Tap any word for details · long-press to add to graph';

  @override
  String get readerTitle => 'Smart Reader';

  @override
  String get readerTitleHint => 'Title (optional) — saved to history';

  @override
  String get readerTranslateWithAi => 'Translate with AI';

  @override
  String get readerTranslationEnglish => 'English';

  @override
  String get readerTranslationFailed =>
      'Translation failed. Check your connection or API key.';

  @override
  String get readerWordByWord => 'Word-by-word';

  @override
  String readerWordsCount(int count) {
    return '$count words';
  }

  @override
  String get saveStory => 'Save story';

  @override
  String searchError(String error) {
    return 'Error: $error';
  }

  @override
  String get searchNoResults => 'No results';

  @override
  String get searchRecent => 'Recent';

  @override
  String get settingsAboutDataSources => 'Data sources';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutWords => 'Words';

  @override
  String get settingsAppGuide => 'App guide';

  @override
  String get settingsAppGuideSubtitle => 'Replay the feature walkthrough';

  @override
  String get settingsBaseUrl => 'Base URL';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsDarkModeSubtitle => 'Default theme';

  @override
  String get settingsFreeAiBody =>
      'Both have free tiers — no card needed:\n• Gemini Flash — get a key at aistudio.google.com\n• Groq (Custom Endpoint) — Base URL https://api.groq.com/openai, model openai/gpt-oss-20b, key from console.groq.com';

  @override
  String get settingsFreeAiTitle => 'Use AI for free';

  @override
  String get settingsLanguage => 'App language';

  @override
  String get settingsLanguageSubtitle =>
      'Used for meanings, memory tricks and labels';

  @override
  String get settingsModelName => 'Model name';

  @override
  String get settingsNotifOnOpen => 'Notify on app open';

  @override
  String get settingsNotifOnOpenSubtitle => 'Show word when you open the app';

  @override
  String get settingsNotifTime => 'Notification time';

  @override
  String get settingsRateApp => 'Rate the app';

  @override
  String get settingsRateAppSubtitle => 'Opens Play Store';

  @override
  String get settingsSectionAbout => 'ABOUT';

  @override
  String get settingsSectionActions => 'ACTIONS';

  @override
  String get settingsSectionAiProvider => 'AI PROVIDER';

  @override
  String get settingsSectionAppearance => 'APPEARANCE';

  @override
  String get settingsSectionNotifications => 'NOTIFICATIONS';

  @override
  String get settingsShareApp => 'Share Sinosphere';

  @override
  String get settingsShareAppSubtitle => 'Tell a friend about the app';

  @override
  String settingsShareText(String url) {
    return 'Learn Chinese & Korean vocabulary with Sinosphere! $url';
  }

  @override
  String get settingsTestConnection => 'Test connection';

  @override
  String get settingsTestFailed =>
      '✗ Connection failed. Check your API key and try again.';

  @override
  String settingsTestFailedWithError(String error) {
    return '✗ Connection failed:\n$error';
  }

  @override
  String settingsTestOk(String result) {
    return '✓ Connected — sample story for 一:\n$result';
  }

  @override
  String get settingsTesting => 'Testing…';

  @override
  String get settingsTimeAm => 'AM';

  @override
  String get settingsTimePm => 'PM';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsWordOfDay => 'Word of the day';

  @override
  String get settingsWordOfDaySubtitle => 'Daily vocabulary notification';

  @override
  String get shellBackToExit => 'Press back again to exit';

  @override
  String get shellTabDecks => 'Decks';

  @override
  String get shellTabDict => 'Dict';

  @override
  String get collectionsPickDeck => 'Choose a deck to see its words';

  @override
  String get shellTabExplore => 'Explore';

  @override
  String get shellTabGraph => 'Graph';

  @override
  String get shellTabReader => 'Reader';

  @override
  String get splashTagline => 'Decode Words. Discover Meaning.';

  @override
  String get tagMeaning => 'Meaning';

  @override
  String get tagPictograph => 'Pictograph';

  @override
  String get tagSound => 'Sound';

  @override
  String tapToPasteStory(String symbol) {
    return 'Tap to paste story for $symbol';
  }

  @override
  String get soundSheetTitle => 'HÁN-VIỆT SOUND';

  @override
  String soundSheetCount(int count, String sound) {
    return '$count characters read $sound';
  }

  @override
  String get soundSheetEmpty => 'No characters found with this reading.';

  @override
  String get soundSheetOtherTones => 'SAME SYLLABLE, OTHER TONES';

  @override
  String heroHanVietSameSound(String sound) {
    return 'All characters read $sound';
  }

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get charOfDayBadge => 'Character of the day';

  @override
  String get graphSaveImage => 'Save graph as image';

  @override
  String soundSheetShowRare(int count) {
    return 'Show $count rare or traditional forms';
  }

  @override
  String get speakTooltip => 'Listen';

  @override
  String speakNoVoice(String lang) {
    return 'No $lang voice on this device. Install one in your system speech (text-to-speech) settings.';
  }

  @override
  String get speakLangChinese => 'Chinese';

  @override
  String get speakLangKorean => 'Korean';

  @override
  String get readerReadAloud => 'Read aloud';

  @override
  String get readerPause => 'Pause';

  @override
  String get readerResume => 'Resume';

  @override
  String get readerStop => 'Stop';

  @override
  String get ttsSpeed => 'Reading speed';
}
