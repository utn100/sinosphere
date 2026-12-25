import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @breakdownPill.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get breakdownPill;

  /// No description provided for @coachBookmarkBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark to add this character to your collection. Find it later in the Decks tab.'**
  String get coachBookmarkBody;

  /// No description provided for @coachBookmarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to your deck'**
  String get coachBookmarkTitle;

  /// No description provided for @coachComponentBody.
  ///
  /// In en, this message translates to:
  /// **'Each picture tile is a building block of the character. Tap a part\'s tile to open its dictionary card.'**
  String get coachComponentBody;

  /// No description provided for @coachComponentTitle.
  ///
  /// In en, this message translates to:
  /// **'How it\'s built'**
  String get coachComponentTitle;

  /// No description provided for @coachGraphCanvasBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a node to expand its siblings or compounds. Long-press for a quick gloss. Pinch to zoom, drag to pan.'**
  String get coachGraphCanvasBody;

  /// No description provided for @coachGraphCanvasTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore the network'**
  String get coachGraphCanvasTitle;

  /// No description provided for @coachGraphNavBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the Graph tab to explore a 3-tier radical network. See how characters share roots across Chinese, Korean, and Vietnamese.'**
  String get coachGraphNavBody;

  /// No description provided for @coachGraphNavTitle.
  ///
  /// In en, this message translates to:
  /// **'The Graph — heart of the app'**
  String get coachGraphNavTitle;

  /// No description provided for @coachGraphRadicalBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to expand the radical picker and jump to any root character. The pill shows the active radical and its reading.'**
  String get coachGraphRadicalBody;

  /// No description provided for @coachGraphRadicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by radical'**
  String get coachGraphRadicalTitle;

  /// No description provided for @coachGraphSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Type any character or word to jump to it in the network. The focal node updates instantly.'**
  String get coachGraphSearchBody;

  /// No description provided for @coachGraphSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search the graph'**
  String get coachGraphSearchTitle;

  /// No description provided for @coachModeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap ZH for Chinese or KR for Korean. Each mode has its own readings, decks, and word graph.'**
  String get coachModeBody;

  /// No description provided for @coachModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch language mode'**
  String get coachModeTitle;

  /// No description provided for @coachNodeComponentBody.
  ///
  /// In en, this message translates to:
  /// **'These are its building blocks. Tap a component to expand its own radical family.'**
  String get coachNodeComponentBody;

  /// No description provided for @coachNodeComponentTitle.
  ///
  /// In en, this message translates to:
  /// **'Component radicals'**
  String get coachNodeComponentTitle;

  /// No description provided for @coachNodeCompoundBody.
  ///
  /// In en, this message translates to:
  /// **'These are words that use this character. Tap to see the full definition.'**
  String get coachNodeCompoundBody;

  /// No description provided for @coachNodeCompoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Compound words'**
  String get coachNodeCompoundTitle;

  /// No description provided for @coachNodeFocalBody.
  ///
  /// In en, this message translates to:
  /// **'This is the character you\'re exploring. Tap it to open its Dict card.'**
  String get coachNodeFocalBody;

  /// No description provided for @coachNodeFocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Focal character'**
  String get coachNodeFocalTitle;

  /// No description provided for @coachNodeSiblingBody.
  ///
  /// In en, this message translates to:
  /// **'These share the same root radical. Tap one to pivot the whole graph around it.'**
  String get coachNodeSiblingBody;

  /// No description provided for @coachNodeSiblingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sibling characters'**
  String get coachNodeSiblingTitle;

  /// No description provided for @coachSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Search by character (大), pinyin (dà), Hán-Việt (ĐẠI), or English meaning.'**
  String get coachSearchBody;

  /// No description provided for @coachSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search anything'**
  String get coachSearchTitle;

  /// No description provided for @coachSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Change theme, notification time, and re-view this guide any time from the Settings screen.'**
  String get coachSettingsBody;

  /// No description provided for @coachSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & preferences'**
  String get coachSettingsTitle;

  /// No description provided for @coachSkip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get coachSkip;

  /// No description provided for @coachTapToContinue.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to continue'**
  String get coachTapToContinue;

  /// No description provided for @collectionsAllMemorisedPage.
  ///
  /// In en, this message translates to:
  /// **'All words on this page memorized!'**
  String get collectionsAllMemorisedPage;

  /// No description provided for @collectionsAllMemorized.
  ///
  /// In en, this message translates to:
  /// **'All words memorized! 🎉'**
  String get collectionsAllMemorized;

  /// No description provided for @collectionsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get collectionsCancel;

  /// No description provided for @collectionsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get collectionsCreate;

  /// No description provided for @collectionsDailyPractice.
  ///
  /// In en, this message translates to:
  /// **'Daily Practice'**
  String get collectionsDailyPractice;

  /// No description provided for @collectionsDailyPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'Practice writing 10 random words'**
  String get collectionsDailyPracticeSub;

  /// No description provided for @collectionsEmptyDeck.
  ///
  /// In en, this message translates to:
  /// **'No words in this deck yet.'**
  String get collectionsEmptyDeck;

  /// No description provided for @collectionsExploreHanjaGraph.
  ///
  /// In en, this message translates to:
  /// **'Explore Hanja Graph'**
  String get collectionsExploreHanjaGraph;

  /// No description provided for @collectionsHsk1Desc.
  ///
  /// In en, this message translates to:
  /// **'Core basics'**
  String get collectionsHsk1Desc;

  /// No description provided for @collectionsHsk2Desc.
  ///
  /// In en, this message translates to:
  /// **'Everyday use'**
  String get collectionsHsk2Desc;

  /// No description provided for @collectionsHsk3Desc.
  ///
  /// In en, this message translates to:
  /// **'Conversational'**
  String get collectionsHsk3Desc;

  /// No description provided for @collectionsHsk4Desc.
  ///
  /// In en, this message translates to:
  /// **'Upper intermediate'**
  String get collectionsHsk4Desc;

  /// No description provided for @collectionsHsk5Desc.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get collectionsHsk5Desc;

  /// No description provided for @collectionsHsk6Desc.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get collectionsHsk6Desc;

  /// No description provided for @collectionsHsk7Desc.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get collectionsHsk7Desc;

  /// No description provided for @collectionsHskLevels.
  ///
  /// In en, this message translates to:
  /// **'HSK Levels'**
  String get collectionsHskLevels;

  /// No description provided for @collectionsHvResonance.
  ///
  /// In en, this message translates to:
  /// **'Curated by Hán-Việt resonance'**
  String get collectionsHvResonance;

  /// No description provided for @collectionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Load error'**
  String get collectionsLoadError;

  /// No description provided for @collectionsMemorisedOnPage.
  ///
  /// In en, this message translates to:
  /// **'Memorized on this page: {count}'**
  String collectionsMemorisedOnPage(int count);

  /// No description provided for @collectionsMemorizedName.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get collectionsMemorizedName;

  /// No description provided for @collectionsMixedHv.
  ///
  /// In en, this message translates to:
  /// **'Mixed HV'**
  String get collectionsMixedHv;

  /// No description provided for @collectionsMyCollections.
  ///
  /// In en, this message translates to:
  /// **'My Collections'**
  String get collectionsMyCollections;

  /// No description provided for @collectionsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get collectionsNameHint;

  /// No description provided for @collectionsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get collectionsNew;

  /// No description provided for @collectionsNewCollection.
  ///
  /// In en, this message translates to:
  /// **'New Collection'**
  String get collectionsNewCollection;

  /// No description provided for @collectionsNext.
  ///
  /// In en, this message translates to:
  /// **'Next →'**
  String get collectionsNext;

  /// No description provided for @collectionsNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet.'**
  String get collectionsNoBookmarks;

  /// No description provided for @collectionsNoCustom.
  ///
  /// In en, this message translates to:
  /// **'No custom collections yet.'**
  String get collectionsNoCustom;

  /// No description provided for @collectionsNoMemorized.
  ///
  /// In en, this message translates to:
  /// **'No memorized words yet.'**
  String get collectionsNoMemorized;

  /// No description provided for @collectionsNoWordsFound.
  ///
  /// In en, this message translates to:
  /// **'No words found'**
  String get collectionsNoWordsFound;

  /// No description provided for @collectionsOneWord.
  ///
  /// In en, this message translates to:
  /// **'1 word'**
  String get collectionsOneWord;

  /// No description provided for @collectionsOpenPivot.
  ///
  /// In en, this message translates to:
  /// **'Open Pivot network'**
  String get collectionsOpenPivot;

  /// No description provided for @collectionsPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String collectionsPageOf(int page, int total);

  /// No description provided for @collectionsPracticeReading.
  ///
  /// In en, this message translates to:
  /// **'Practice Reading'**
  String get collectionsPracticeReading;

  /// No description provided for @collectionsPracticeReadingSub.
  ///
  /// In en, this message translates to:
  /// **'AI story from your saved words'**
  String get collectionsPracticeReadingSub;

  /// No description provided for @collectionsPrev.
  ///
  /// In en, this message translates to:
  /// **'← Prev'**
  String get collectionsPrev;

  /// No description provided for @collectionsRecentlyBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Recently Bookmarked'**
  String get collectionsRecentlyBookmarked;

  /// No description provided for @collectionsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get collectionsReset;

  /// No description provided for @collectionsResetBody.
  ///
  /// In en, this message translates to:
  /// **'All checked-off words will be restored to this list.'**
  String get collectionsResetBody;

  /// No description provided for @collectionsResetCount.
  ///
  /// In en, this message translates to:
  /// **'Reset ({count})'**
  String collectionsResetCount(int count);

  /// No description provided for @collectionsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset memorized?'**
  String get collectionsResetTitle;

  /// No description provided for @collectionsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get collectionsRetry;

  /// No description provided for @collectionsSinoKorean.
  ///
  /// In en, this message translates to:
  /// **'% Sino-Korean'**
  String get collectionsSinoKorean;

  /// No description provided for @collectionsStrongHv.
  ///
  /// In en, this message translates to:
  /// **'Strong HV'**
  String get collectionsStrongHv;

  /// No description provided for @collectionsTapChar.
  ///
  /// In en, this message translates to:
  /// **'Tap any character above to open its dictionary card'**
  String get collectionsTapChar;

  /// No description provided for @collectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Decks & Collections'**
  String get collectionsTitle;

  /// No description provided for @collectionsTopicBody.
  ///
  /// In en, this message translates to:
  /// **'Body & Mind'**
  String get collectionsTopicBody;

  /// No description provided for @collectionsTopicBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business & Economy'**
  String get collectionsTopicBusiness;

  /// No description provided for @collectionsTopicCity.
  ///
  /// In en, this message translates to:
  /// **'City & Places'**
  String get collectionsTopicCity;

  /// No description provided for @collectionsTopicCognates.
  ///
  /// In en, this message translates to:
  /// **'Strong HV Cognates'**
  String get collectionsTopicCognates;

  /// No description provided for @collectionsTopicCollections.
  ///
  /// In en, this message translates to:
  /// **'Topic Collections'**
  String get collectionsTopicCollections;

  /// No description provided for @collectionsTopicEmotions.
  ///
  /// In en, this message translates to:
  /// **'Emotions & Character'**
  String get collectionsTopicEmotions;

  /// No description provided for @collectionsTopicFamily.
  ///
  /// In en, this message translates to:
  /// **'Family & Society'**
  String get collectionsTopicFamily;

  /// No description provided for @collectionsTopicFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Drink'**
  String get collectionsTopicFood;

  /// No description provided for @collectionsTopicLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning & Knowledge'**
  String get collectionsTopicLearning;

  /// No description provided for @collectionsTopicNature.
  ///
  /// In en, this message translates to:
  /// **'Nature & Cosmos'**
  String get collectionsTopicNature;

  /// No description provided for @collectionsTopicSongs.
  ///
  /// In en, this message translates to:
  /// **'Popular Song Vocab'**
  String get collectionsTopicSongs;

  /// No description provided for @collectionsTopicTime.
  ///
  /// In en, this message translates to:
  /// **'Time & History'**
  String get collectionsTopicTime;

  /// No description provided for @collectionsTopicTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel & Transport'**
  String get collectionsTopicTravel;

  /// No description provided for @collectionsTopikADesc.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get collectionsTopikADesc;

  /// No description provided for @collectionsTopikBDesc.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get collectionsTopikBDesc;

  /// No description provided for @collectionsTopikCDesc.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get collectionsTopikCDesc;

  /// No description provided for @collectionsTopikLevels.
  ///
  /// In en, this message translates to:
  /// **'TOPIK Levels'**
  String get collectionsTopikLevels;

  /// No description provided for @collectionsTopikProgress.
  ///
  /// In en, this message translates to:
  /// **'TOPIK {band} progress'**
  String collectionsTopikProgress(String band);

  /// No description provided for @collectionsWordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String collectionsWordsCount(int count);

  /// No description provided for @collectionsWordsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} words total'**
  String collectionsWordsTotal(String count);

  /// No description provided for @dictAntonyms.
  ///
  /// In en, this message translates to:
  /// **'Antonyms'**
  String get dictAntonyms;

  /// No description provided for @dictBackTo.
  ///
  /// In en, this message translates to:
  /// **'Back to {symbol}'**
  String dictBackTo(String symbol);

  /// No description provided for @dictBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get dictBookmark;

  /// No description provided for @dictBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get dictBookmarked;

  /// No description provided for @dictCharNotFound.
  ///
  /// In en, this message translates to:
  /// **'Character not found'**
  String get dictCharNotFound;

  /// No description provided for @dictCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'\"{text}\" copied to clipboard'**
  String dictCopiedToClipboard(String text);

  /// No description provided for @dictErrorLoadingCharacter.
  ///
  /// In en, this message translates to:
  /// **'Error loading character'**
  String get dictErrorLoadingCharacter;

  /// No description provided for @dictExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get dictExample;

  /// No description provided for @dictExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get dictExamples;

  /// No description provided for @dictExploreComponentGraph.
  ///
  /// In en, this message translates to:
  /// **'Explore Component Graph'**
  String get dictExploreComponentGraph;

  /// No description provided for @dictExploreHanjaGraph.
  ///
  /// In en, this message translates to:
  /// **'Explore Hanja Graph'**
  String get dictExploreHanjaGraph;

  /// No description provided for @dictFrequentCompounds.
  ///
  /// In en, this message translates to:
  /// **'FREQUENT COMPOUNDS'**
  String get dictFrequentCompounds;

  /// No description provided for @dictHanjaAnalysis.
  ///
  /// In en, this message translates to:
  /// **'HANJA ANALYSIS'**
  String get dictHanjaAnalysis;

  /// No description provided for @dictKoreanCompounds.
  ///
  /// In en, this message translates to:
  /// **'KOREAN COMPOUNDS'**
  String get dictKoreanCompounds;

  /// No description provided for @dictKrSearchExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 학교 · hak-gyo · school'**
  String get dictKrSearchExample;

  /// No description provided for @dictPhoneticShort.
  ///
  /// In en, this message translates to:
  /// **'phon.'**
  String get dictPhoneticShort;

  /// No description provided for @dictPivotNetwork.
  ///
  /// In en, this message translates to:
  /// **'Pivot network — {hangul} · {hanja}'**
  String dictPivotNetwork(String hangul, String hanja);

  /// No description provided for @dictRadicalNetwork.
  ///
  /// In en, this message translates to:
  /// **'3-tier radical network — {symbol} · {hanViet}'**
  String dictRadicalNetwork(String symbol, String hanViet);

  /// No description provided for @dictSearchHintKr.
  ///
  /// In en, this message translates to:
  /// **'Search: 학교 / hak-gyo / school...'**
  String get dictSearchHintKr;

  /// No description provided for @dictSearchHintZh.
  ///
  /// In en, this message translates to:
  /// **'Search: 晨 / chén / morning / THẦN...'**
  String get dictSearchHintZh;

  /// No description provided for @dictSearchKoreanWords.
  ///
  /// In en, this message translates to:
  /// **'Search Korean words above'**
  String get dictSearchKoreanWords;

  /// No description provided for @dictSemanticShort.
  ///
  /// In en, this message translates to:
  /// **'sem.'**
  String get dictSemanticShort;

  /// No description provided for @dictSynonyms.
  ///
  /// In en, this message translates to:
  /// **'Synonyms'**
  String get dictSynonyms;

  /// No description provided for @dictTapCharHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any character above to open its dictionary card'**
  String get dictTapCharHint;

  /// No description provided for @dictTapHanjaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a Hanja character above to explore its Chinese etymology'**
  String get dictTapHanjaHint;

  /// No description provided for @dictWordRelations.
  ///
  /// In en, this message translates to:
  /// **'WORD RELATIONS'**
  String get dictWordRelations;

  /// No description provided for @dictWordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String dictWordsCount(int count);

  /// No description provided for @generateWithAi.
  ///
  /// In en, this message translates to:
  /// **'Generate with AI'**
  String get generateWithAi;

  /// No description provided for @generatingStory.
  ///
  /// In en, this message translates to:
  /// **'Generating memory trick…'**
  String get generatingStory;

  /// No description provided for @graphActionDict.
  ///
  /// In en, this message translates to:
  /// **'Dict'**
  String get graphActionDict;

  /// No description provided for @graphActionGraph.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get graphActionGraph;

  /// No description provided for @graphBrowsePivots.
  ///
  /// In en, this message translates to:
  /// **'Browse Sino-Korean pivots below:'**
  String get graphBrowsePivots;

  /// No description provided for @graphClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get graphClear;

  /// No description provided for @graphCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get graphCollapse;

  /// No description provided for @graphConjFullForm.
  ///
  /// In en, this message translates to:
  /// **'Full form: {stem} + conjugation ending → {form}'**
  String graphConjFullForm(String stem, String form);

  /// No description provided for @graphConjHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a cell to see the breakdown'**
  String get graphConjHint;

  /// No description provided for @graphConjStem.
  ///
  /// In en, this message translates to:
  /// **'Stem: {stem}-'**
  String graphConjStem(String stem);

  /// No description provided for @graphExploring.
  ///
  /// In en, this message translates to:
  /// **'Exploring: '**
  String get graphExploring;

  /// No description provided for @graphFocusLens.
  ///
  /// In en, this message translates to:
  /// **'Focus Lens'**
  String get graphFocusLens;

  /// No description provided for @graphFormalityCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get graphFormalityCasual;

  /// No description provided for @graphFormalityFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get graphFormalityFormal;

  /// No description provided for @graphFormalityPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get graphFormalityPolite;

  /// No description provided for @graphHintBar.
  ///
  /// In en, this message translates to:
  /// **'Tap component → expand siblings  ·  Tap character → show words  ·  Long-press character → Dict card  ·  Tap focal → Dict card'**
  String get graphHintBar;

  /// No description provided for @graphInspectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a node to inspect · KR nodes right · ZH nodes left'**
  String get graphInspectHint;

  /// No description provided for @graphKrSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search: 학교 / 전화 / school...'**
  String get graphKrSearchHint;

  /// No description provided for @graphLegendPhonetic.
  ///
  /// In en, this message translates to:
  /// **'Phonetic'**
  String get graphLegendPhonetic;

  /// No description provided for @graphLegendPictographic.
  ///
  /// In en, this message translates to:
  /// **'Pictographic'**
  String get graphLegendPictographic;

  /// No description provided for @graphLegendRelated.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get graphLegendRelated;

  /// No description provided for @graphLegendSemantic.
  ///
  /// In en, this message translates to:
  /// **'Semantic'**
  String get graphLegendSemantic;

  /// No description provided for @graphLongPressTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: long-press a character node to open its Dict card'**
  String get graphLongPressTip;

  /// No description provided for @graphNativeKoreanWord.
  ///
  /// In en, this message translates to:
  /// **' is a native Korean word — no Hanja pivot graph available.'**
  String get graphNativeKoreanWord;

  /// No description provided for @graphNoPivotData.
  ///
  /// In en, this message translates to:
  /// **'No data for this pivot'**
  String get graphNoPivotData;

  /// No description provided for @graphNoRelated.
  ///
  /// In en, this message translates to:
  /// **'No related words found'**
  String get graphNoRelated;

  /// No description provided for @graphNodeLess.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get graphNodeLess;

  /// No description provided for @graphNodeMore.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get graphNodeMore;

  /// No description provided for @graphNothingSoundsLike.
  ///
  /// In en, this message translates to:
  /// **'Nothing sounds like this character'**
  String get graphNothingSoundsLike;

  /// No description provided for @graphPivotError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get graphPivotError;

  /// No description provided for @graphRelatedError.
  ///
  /// In en, this message translates to:
  /// **'Error loading related words'**
  String get graphRelatedError;

  /// No description provided for @graphRelatedWords.
  ///
  /// In en, this message translates to:
  /// **'RELATED WORDS'**
  String get graphRelatedWords;

  /// No description provided for @graphSelectRadical.
  ///
  /// In en, this message translates to:
  /// **'SELECT A ROOT RADICAL (BỘ THỦ)'**
  String get graphSelectRadical;

  /// No description provided for @graphShowAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String graphShowAll(int count);

  /// No description provided for @graphSoundSummary.
  ///
  /// In en, this message translates to:
  /// **'{anchor} · {count} same sound'**
  String graphSoundSummary(String anchor, int count);

  /// No description provided for @graphSoundsLike.
  ///
  /// In en, this message translates to:
  /// **'Sounds like'**
  String get graphSoundsLike;

  /// No description provided for @graphStemDo.
  ///
  /// In en, this message translates to:
  /// **'do'**
  String get graphStemDo;

  /// No description provided for @graphStemEat.
  ///
  /// In en, this message translates to:
  /// **'eat'**
  String get graphStemEat;

  /// No description provided for @graphStemGo.
  ///
  /// In en, this message translates to:
  /// **'go'**
  String get graphStemGo;

  /// No description provided for @graphStemLearn.
  ///
  /// In en, this message translates to:
  /// **'learn'**
  String get graphStemLearn;

  /// No description provided for @graphTapAnyChar.
  ///
  /// In en, this message translates to:
  /// **'Tap any character to open its dictionary card'**
  String get graphTapAnyChar;

  /// No description provided for @graphTapNodeTip.
  ///
  /// In en, this message translates to:
  /// **'Tap a node to expand it. Components drill into radicals · Siblings share the same root · Compounds show word meanings.'**
  String get graphTapNodeTip;

  /// No description provided for @graphTenseFuture.
  ///
  /// In en, this message translates to:
  /// **'Future'**
  String get graphTenseFuture;

  /// No description provided for @graphTensePast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get graphTensePast;

  /// No description provided for @graphTensePresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get graphTensePresent;

  /// No description provided for @heroHanViet.
  ///
  /// In en, this message translates to:
  /// **'Hán-Việt'**
  String get heroHanViet;

  /// No description provided for @heroKrHanja.
  ///
  /// In en, this message translates to:
  /// **'KR Hanja'**
  String get heroKrHanja;

  /// No description provided for @heroPinyinLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinyin'**
  String get heroPinyinLabel;

  /// No description provided for @heroStrokes.
  ///
  /// In en, this message translates to:
  /// **'Strokes'**
  String get heroStrokes;

  /// No description provided for @howItsBuilt.
  ///
  /// In en, this message translates to:
  /// **'HOW IT\'S BUILT'**
  String get howItsBuilt;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @lookUpOnGoogle.
  ///
  /// In en, this message translates to:
  /// **'Look up on Google'**
  String get lookUpOnGoogle;

  /// No description provided for @memoryTrick.
  ///
  /// In en, this message translates to:
  /// **'Memory trick'**
  String get memoryTrick;

  /// No description provided for @noComponentData.
  ///
  /// In en, this message translates to:
  /// **'No component data available'**
  String get noComponentData;

  /// No description provided for @noPictureYet.
  ///
  /// In en, this message translates to:
  /// **'no picture yet'**
  String get noPictureYet;

  /// No description provided for @noStoryYet.
  ///
  /// In en, this message translates to:
  /// **'No memory trick yet.'**
  String get noStoryYet;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily vocabulary word'**
  String get notifChannelDescription;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Daily Word'**
  String get notifChannelName;

  /// No description provided for @notifTaglineDailyWordHere.
  ///
  /// In en, this message translates to:
  /// **'Your daily word is here 🌟'**
  String get notifTaglineDailyWordHere;

  /// No description provided for @notifTaglineKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Let\'s learn one more new word today 🔥'**
  String get notifTaglineKeepGoing;

  /// No description provided for @notifTaglineTimeToLearn.
  ///
  /// In en, this message translates to:
  /// **'Time to learn a new word! 🌱'**
  String get notifTaglineTimeToLearn;

  /// No description provided for @notifTaglineTodaysWord.
  ///
  /// In en, this message translates to:
  /// **'Today\'s word ✨'**
  String get notifTaglineTodaysWord;

  /// No description provided for @notifTaglineWordOfDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day 📚'**
  String get notifTaglineWordOfDay;

  /// No description provided for @pasteStoryField.
  ///
  /// In en, this message translates to:
  /// **'Paste the story here…'**
  String get pasteStoryField;

  /// No description provided for @pasteStoryHint.
  ///
  /// In en, this message translates to:
  /// **'Copy from Google results and paste below'**
  String get pasteStoryHint;

  /// No description provided for @pasteStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste story for {symbol}'**
  String pasteStoryTitle(String symbol);

  /// No description provided for @practiceAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get practiceAgain;

  /// No description provided for @practiceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get practiceClear;

  /// No description provided for @practiceDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Practice'**
  String get practiceDailyTitle;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get practiceDone;

  /// No description provided for @practiceGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get practiceGotIt;

  /// No description provided for @practiceHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get practiceHide;

  /// No description provided for @practiceNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get practiceNext;

  /// No description provided for @practiceNoWords.
  ///
  /// In en, this message translates to:
  /// **'No words to practice yet.\nBookmark some words first!'**
  String get practiceNoWords;

  /// No description provided for @practicePercentCorrect.
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String practicePercentCorrect(int percent);

  /// No description provided for @practiceProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String practiceProgress(int current, int total);

  /// No description provided for @practiceReadingConfigureAi.
  ///
  /// In en, this message translates to:
  /// **'Configure AI in Settings to generate practice stories →'**
  String get practiceReadingConfigureAi;

  /// No description provided for @practiceReadingEmptyPool.
  ///
  /// In en, this message translates to:
  /// **'Bookmark or mark some words as memorized first, then come back to generate a story from them.'**
  String get practiceReadingEmptyPool;

  /// No description provided for @practiceReadingFailed.
  ///
  /// In en, this message translates to:
  /// **'Story generation failed. Check your connection or API key.'**
  String get practiceReadingFailed;

  /// No description provided for @practiceReadingGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate story'**
  String get practiceReadingGenerate;

  /// No description provided for @practiceReadingIntro.
  ///
  /// In en, this message translates to:
  /// **'A short story woven from the words you\'ve bookmarked and memorized — read it to practice in context.'**
  String get practiceReadingIntro;

  /// No description provided for @practiceReadingOpenReader.
  ///
  /// In en, this message translates to:
  /// **'Read it (annotate & open Reader)'**
  String get practiceReadingOpenReader;

  /// No description provided for @practiceReadingRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get practiceReadingRegenerate;

  /// No description provided for @practiceReadingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get practiceReadingRetry;

  /// No description provided for @practiceReadingStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice story'**
  String get practiceReadingStoryTitle;

  /// No description provided for @practiceReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Reading'**
  String get practiceReadingTitle;

  /// No description provided for @practiceReadingWordsReady.
  ///
  /// In en, this message translates to:
  /// **'{count} words ready'**
  String practiceReadingWordsReady(int count);

  /// No description provided for @practiceReadingWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your story…'**
  String get practiceReadingWriting;

  /// No description provided for @practiceRetryProgress.
  ///
  /// In en, this message translates to:
  /// **'Retry {current} of {total}'**
  String practiceRetryProgress(int current, int total);

  /// No description provided for @practiceRetryRound.
  ///
  /// In en, this message translates to:
  /// **'Retry Round'**
  String get practiceRetryRound;

  /// No description provided for @practiceReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get practiceReveal;

  /// No description provided for @practiceTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get practiceTryAgain;

  /// No description provided for @readerAddStarred.
  ///
  /// In en, this message translates to:
  /// **'Add {count} starred → Bookmarks'**
  String readerAddStarred(int count);

  /// No description provided for @readerAddedToDeck.
  ///
  /// In en, this message translates to:
  /// **'Added {count} words to deck'**
  String readerAddedToDeck(int count);

  /// No description provided for @readerAiTranslation.
  ///
  /// In en, this message translates to:
  /// **'AI Translation'**
  String get readerAiTranslation;

  /// No description provided for @readerAnalyzeButton.
  ///
  /// In en, this message translates to:
  /// **'Analyze · Extract Vocabulary'**
  String get readerAnalyzeButton;

  /// No description provided for @readerAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing…'**
  String get readerAnalyzing;

  /// No description provided for @readerAnnotateButton.
  ///
  /// In en, this message translates to:
  /// **'Annotate · Extract Vocabulary'**
  String get readerAnnotateButton;

  /// No description provided for @readerAnnotatedBadge.
  ///
  /// In en, this message translates to:
  /// **'Annotated'**
  String get readerAnnotatedBadge;

  /// No description provided for @readerAnnotating.
  ///
  /// In en, this message translates to:
  /// **'Annotating…'**
  String get readerAnnotating;

  /// No description provided for @readerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get readerCancel;

  /// No description provided for @readerConfigureAi.
  ///
  /// In en, this message translates to:
  /// **'Configure AI in Settings to translate →'**
  String get readerConfigureAi;

  /// No description provided for @readerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get readerCreate;

  /// No description provided for @readerCreateDeckCount.
  ///
  /// In en, this message translates to:
  /// **'Create new deck ({count} words)'**
  String readerCreateDeckCount(int count);

  /// No description provided for @readerCreateNewDeck.
  ///
  /// In en, this message translates to:
  /// **'Create new deck…'**
  String get readerCreateNewDeck;

  /// No description provided for @readerDeckNameHint.
  ///
  /// In en, this message translates to:
  /// **'Deck name'**
  String get readerDeckNameHint;

  /// No description provided for @readerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get readerDelete;

  /// No description provided for @readerDeleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from history?'**
  String readerDeleteEntryBody(String title);

  /// No description provided for @readerDeleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get readerDeleteEntryTitle;

  /// No description provided for @readerExistingDecks.
  ///
  /// In en, this message translates to:
  /// **'EXISTING DECKS'**
  String get readerExistingDecks;

  /// No description provided for @readerExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting…'**
  String get readerExtracting;

  /// No description provided for @readerFromImage.
  ///
  /// In en, this message translates to:
  /// **'From image'**
  String get readerFromImage;

  /// No description provided for @readerHanjaLabel.
  ///
  /// In en, this message translates to:
  /// **'Hanja'**
  String get readerHanjaLabel;

  /// No description provided for @readerHarvestTitle.
  ///
  /// In en, this message translates to:
  /// **'VOCABULARY HARVEST'**
  String get readerHarvestTitle;

  /// No description provided for @readerHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get readerHighlight;

  /// No description provided for @readerHighlightOn.
  ///
  /// In en, this message translates to:
  /// **'Highlight On'**
  String get readerHighlightOn;

  /// No description provided for @readerHintPasteKr.
  ///
  /// In en, this message translates to:
  /// **'Paste Korean text here…'**
  String get readerHintPasteKr;

  /// No description provided for @readerHintPasteZh.
  ///
  /// In en, this message translates to:
  /// **'Paste Chinese text here…'**
  String get readerHintPasteZh;

  /// No description provided for @readerHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reading history yet.'**
  String get readerHistoryEmpty;

  /// No description provided for @readerHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'READING HISTORY'**
  String get readerHistoryTitle;

  /// No description provided for @readerImageError.
  ///
  /// In en, this message translates to:
  /// **'Could not read image: {error}'**
  String readerImageError(String error);

  /// No description provided for @readerNewDeck.
  ///
  /// In en, this message translates to:
  /// **'New Deck'**
  String get readerNewDeck;

  /// No description provided for @readerNoKrText.
  ///
  /// In en, this message translates to:
  /// **'No Korean text found in image'**
  String get readerNoKrText;

  /// No description provided for @readerNoZhText.
  ///
  /// In en, this message translates to:
  /// **'No Chinese text found in image'**
  String get readerNoZhText;

  /// No description provided for @readerPasteText.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get readerPasteText;

  /// No description provided for @readerPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get readerPickCamera;

  /// No description provided for @readerPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get readerPickGallery;

  /// No description provided for @readerRetryTranslation.
  ///
  /// In en, this message translates to:
  /// **'Retry translation'**
  String get readerRetryTranslation;

  /// No description provided for @readerSamples.
  ///
  /// In en, this message translates to:
  /// **'SAMPLES'**
  String get readerSamples;

  /// No description provided for @readerSaveToDeck.
  ///
  /// In en, this message translates to:
  /// **'Save to Deck'**
  String get readerSaveToDeck;

  /// No description provided for @readerSaveToDecks.
  ///
  /// In en, this message translates to:
  /// **'Save to Decks'**
  String get readerSaveToDecks;

  /// No description provided for @readerSavedAuto.
  ///
  /// In en, this message translates to:
  /// **'Saved to history automatically'**
  String get readerSavedAuto;

  /// No description provided for @readerSubtitleKr.
  ///
  /// In en, this message translates to:
  /// **'Tap words to extract vocabulary'**
  String get readerSubtitleKr;

  /// No description provided for @readerSubtitleZh.
  ///
  /// In en, this message translates to:
  /// **'Interlinear Hán-Việt annotation'**
  String get readerSubtitleZh;

  /// No description provided for @readerTapCharHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any character above to open its dictionary card'**
  String get readerTapCharHint;

  /// No description provided for @readerTapHanjaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a Hanja character above to open its Chinese dictionary'**
  String get readerTapHanjaHint;

  /// No description provided for @readerTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any word for details · long-press to add to graph'**
  String get readerTapHint;

  /// No description provided for @readerTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Reader'**
  String get readerTitle;

  /// No description provided for @readerTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (optional) — saved to history'**
  String get readerTitleHint;

  /// No description provided for @readerTranslateWithAi.
  ///
  /// In en, this message translates to:
  /// **'Translate with AI'**
  String get readerTranslateWithAi;

  /// No description provided for @readerTranslationEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get readerTranslationEnglish;

  /// No description provided for @readerTranslationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation failed. Check your connection or API key.'**
  String get readerTranslationFailed;

  /// No description provided for @readerWordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word-by-word'**
  String get readerWordByWord;

  /// No description provided for @readerWordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String readerWordsCount(int count);

  /// No description provided for @saveStory.
  ///
  /// In en, this message translates to:
  /// **'Save story'**
  String get saveStory;

  /// No description provided for @searchError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String searchError(String error);

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get searchNoResults;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @settingsAboutDataSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get settingsAboutDataSources;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// No description provided for @settingsAboutWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get settingsAboutWords;

  /// No description provided for @settingsAppGuide.
  ///
  /// In en, this message translates to:
  /// **'App guide'**
  String get settingsAppGuide;

  /// No description provided for @settingsAppGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replay the feature walkthrough'**
  String get settingsAppGuideSubtitle;

  /// No description provided for @settingsBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get settingsBaseUrl;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsDarkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default theme'**
  String get settingsDarkModeSubtitle;

  /// No description provided for @settingsFreeAiBody.
  ///
  /// In en, this message translates to:
  /// **'Both have free tiers — no card needed:\n• Gemini Flash — get a key at aistudio.google.com\n• Groq (Custom Endpoint) — Base URL https://api.groq.com/openai, model openai/gpt-oss-20b, key from console.groq.com'**
  String get settingsFreeAiBody;

  /// No description provided for @settingsFreeAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Use AI for free'**
  String get settingsFreeAiTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used for meanings, memory tricks and labels'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsModelName.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get settingsModelName;

  /// No description provided for @settingsNotifOnOpen.
  ///
  /// In en, this message translates to:
  /// **'Notify on app open'**
  String get settingsNotifOnOpen;

  /// No description provided for @settingsNotifOnOpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show word when you open the app'**
  String get settingsNotifOnOpenSubtitle;

  /// No description provided for @settingsNotifTime.
  ///
  /// In en, this message translates to:
  /// **'Notification time'**
  String get settingsNotifTime;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens Play Store'**
  String get settingsRateAppSubtitle;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get settingsSectionAbout;

  /// No description provided for @settingsSectionActions.
  ///
  /// In en, this message translates to:
  /// **'ACTIONS'**
  String get settingsSectionActions;

  /// No description provided for @settingsSectionAiProvider.
  ///
  /// In en, this message translates to:
  /// **'AI PROVIDER'**
  String get settingsSectionAiProvider;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share Sinosphere'**
  String get settingsShareApp;

  /// No description provided for @settingsShareAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend about the app'**
  String get settingsShareAppSubtitle;

  /// No description provided for @settingsShareText.
  ///
  /// In en, this message translates to:
  /// **'Learn Chinese & Korean vocabulary with Sinosphere! {url}'**
  String settingsShareText(String url);

  /// No description provided for @settingsTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get settingsTestConnection;

  /// No description provided for @settingsTestFailed.
  ///
  /// In en, this message translates to:
  /// **'✗ Connection failed. Check your API key and try again.'**
  String get settingsTestFailed;

  /// No description provided for @settingsTestFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'✗ Connection failed:\n{error}'**
  String settingsTestFailedWithError(String error);

  /// No description provided for @settingsTestOk.
  ///
  /// In en, this message translates to:
  /// **'✓ Connected — sample story for 一:\n{result}'**
  String settingsTestOk(String result);

  /// No description provided for @settingsTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get settingsTesting;

  /// No description provided for @settingsTimeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get settingsTimeAm;

  /// No description provided for @settingsTimePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get settingsTimePm;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsWordOfDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get settingsWordOfDay;

  /// No description provided for @settingsWordOfDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily vocabulary notification'**
  String get settingsWordOfDaySubtitle;

  /// No description provided for @shellBackToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get shellBackToExit;

  /// No description provided for @shellTabDecks.
  ///
  /// In en, this message translates to:
  /// **'Decks'**
  String get shellTabDecks;

  /// No description provided for @shellTabDict.
  ///
  /// In en, this message translates to:
  /// **'Dict'**
  String get shellTabDict;

  /// No description provided for @collectionsPickDeck.
  ///
  /// In en, this message translates to:
  /// **'Choose a deck to see its words'**
  String get collectionsPickDeck;

  /// No description provided for @shellTabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get shellTabExplore;

  /// No description provided for @shellTabGraph.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get shellTabGraph;

  /// No description provided for @shellTabReader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get shellTabReader;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Decode Words. Discover Meaning.'**
  String get splashTagline;

  /// No description provided for @tagMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get tagMeaning;

  /// No description provided for @tagPictograph.
  ///
  /// In en, this message translates to:
  /// **'Pictograph'**
  String get tagPictograph;

  /// No description provided for @tagSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get tagSound;

  /// No description provided for @tapToPasteStory.
  ///
  /// In en, this message translates to:
  /// **'Tap to paste story for {symbol}'**
  String tapToPasteStory(String symbol);

  /// No description provided for @soundSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'HÁN-VIỆT SOUND'**
  String get soundSheetTitle;

  /// No description provided for @soundSheetCount.
  ///
  /// In en, this message translates to:
  /// **'{count} characters read {sound}'**
  String soundSheetCount(int count, String sound);

  /// No description provided for @soundSheetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No characters found with this reading.'**
  String get soundSheetEmpty;

  /// No description provided for @soundSheetOtherTones.
  ///
  /// In en, this message translates to:
  /// **'SAME SYLLABLE, OTHER TONES'**
  String get soundSheetOtherTones;

  /// No description provided for @heroHanVietSameSound.
  ///
  /// In en, this message translates to:
  /// **'All characters read {sound}'**
  String heroHanVietSameSound(String sound);

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @charOfDayBadge.
  ///
  /// In en, this message translates to:
  /// **'Character of the day'**
  String get charOfDayBadge;

  /// No description provided for @graphSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Save graph as image'**
  String get graphSaveImage;

  /// No description provided for @soundSheetShowRare.
  ///
  /// In en, this message translates to:
  /// **'Show {count} rare or traditional forms'**
  String soundSheetShowRare(int count);

  /// No description provided for @speakTooltip.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get speakTooltip;

  /// No description provided for @speakNoVoice.
  ///
  /// In en, this message translates to:
  /// **'No {lang} voice on this device. Install one in your system speech (text-to-speech) settings.'**
  String speakNoVoice(String lang);

  /// No description provided for @speakLangChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get speakLangChinese;

  /// No description provided for @speakLangKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get speakLangKorean;

  /// No description provided for @readerReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readerReadAloud;

  /// No description provided for @readerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get readerPause;

  /// No description provided for @readerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get readerResume;

  /// No description provided for @readerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get readerStop;

  /// No description provided for @ttsSpeed.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get ttsSpeed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
