import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ru'),
  ];

  /// No description provided for @holidayTitle.
  ///
  /// In en, this message translates to:
  /// **'A little quiz, every day'**
  String get holidayTitle;

  /// No description provided for @holidaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a topic. Play in short rounds.'**
  String get holidaySubtitle;

  /// No description provided for @roundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {number}'**
  String roundLabel(int number);

  /// No description provided for @allQuestions.
  ///
  /// In en, this message translates to:
  /// **'All questions'**
  String get allQuestions;

  /// No description provided for @nextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get nextRound;

  /// No description provided for @roundQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String roundQuestions(int count);

  /// No description provided for @browseQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Browse quizzes'**
  String get browseQuizzes;

  /// No description provided for @searchQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Search by title, description or category'**
  String get searchQuizzes;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyNightmare.
  ///
  /// In en, this message translates to:
  /// **'Nightmare'**
  String get difficultyNightmare;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @catalogRoot.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get catalogRoot;

  /// No description provided for @catalogInventory.
  ///
  /// In en, this message translates to:
  /// **'{packs} quizzes · {questions} questions'**
  String catalogInventory(int packs, int questions);

  /// No description provided for @catalogPreview.
  ///
  /// In en, this message translates to:
  /// **'The full collection is being migrated. Only Home Alone 1 (Part 1) is playable in the new API so far.'**
  String get catalogPreview;

  /// No description provided for @packPending.
  ///
  /// In en, this message translates to:
  /// **'Play is not connected yet'**
  String get packPending;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No quizzes match your search.'**
  String get noSearchResults;

  /// No description provided for @catalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz catalog'**
  String get catalogTitle;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Public fixture gallery'**
  String get galleryTitle;

  /// No description provided for @joinAdmissionOnly.
  ///
  /// In en, this message translates to:
  /// **'This token is admission-only. It never grants host authority.'**
  String get joinAdmissionOnly;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @submitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit answer'**
  String get submitAnswer;

  /// No description provided for @openGallery.
  ///
  /// In en, this message translates to:
  /// **'Open gallery'**
  String get openGallery;

  /// No description provided for @practiceUnranked.
  ///
  /// In en, this message translates to:
  /// **'Practice is unranked'**
  String get practiceUnranked;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join live quiz'**
  String get joinTitle;

  /// No description provided for @inviteToken.
  ///
  /// In en, this message translates to:
  /// **'Invite token: {token}'**
  String inviteToken(String token);

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System theme'**
  String get systemTheme;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String answer(String answer);

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get correctAnswerLabel;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @startQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start quiz'**
  String get startQuiz;

  /// No description provided for @finishQuiz.
  ///
  /// In en, this message translates to:
  /// **'Finish quiz'**
  String get finishQuiz;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'My results'**
  String get history;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No completed quizzes yet'**
  String get noHistory;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @finishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing…'**
  String get finishing;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String score(int score);

  /// No description provided for @questionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String questionsCount(int count);

  /// No description provided for @catalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quizzes are available yet.'**
  String get catalogEmpty;

  /// No description provided for @catalogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load quizzes.'**
  String get catalogLoadError;

  /// No description provided for @historyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load history.'**
  String get historyLoadError;

  /// No description provided for @resultsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load results.'**
  String get resultsLoadError;

  /// No description provided for @journeyError.
  ///
  /// In en, this message translates to:
  /// **'Unable to continue.'**
  String get journeyError;

  /// No description provided for @newQuiz.
  ///
  /// In en, this message translates to:
  /// **'New quiz'**
  String get newQuiz;

  /// No description provided for @resumeAutoAdvance.
  ///
  /// In en, this message translates to:
  /// **'Resume auto advance'**
  String get resumeAutoAdvance;

  /// No description provided for @autoAdvanceIn.
  ///
  /// In en, this message translates to:
  /// **'Next in {seconds}s · Pause'**
  String autoAdvanceIn(int seconds);

  /// No description provided for @studyLibrary.
  ///
  /// In en, this message translates to:
  /// **'Study library'**
  String get studyLibrary;

  /// No description provided for @studyIntro.
  ///
  /// In en, this message translates to:
  /// **'Understand a topic through examples and connections, then check what you learned.'**
  String get studyIntro;

  /// No description provided for @studyRead.
  ///
  /// In en, this message translates to:
  /// **'Read the article'**
  String get studyRead;

  /// No description provided for @studyContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get studyContents;

  /// No description provided for @studyPractice.
  ///
  /// In en, this message translates to:
  /// **'Self-check · {count, plural, one{{count} question} other{{count} questions}}'**
  String studyPractice(int count);

  /// No description provided for @studySources.
  ///
  /// In en, this message translates to:
  /// **'Sources and further reading'**
  String get studySources;

  /// No description provided for @studyObjectives.
  ///
  /// In en, this message translates to:
  /// **'After studying, you will be able to'**
  String get studyObjectives;

  /// No description provided for @studyUnranked.
  ///
  /// In en, this message translates to:
  /// **'Study self-check · unranked'**
  String get studyUnranked;

  /// No description provided for @studyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get studyCorrect;

  /// No description provided for @studyIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Let\'s understand why'**
  String get studyIncorrect;

  /// No description provided for @studyPause.
  ///
  /// In en, this message translates to:
  /// **'Pause transition'**
  String get studyPause;

  /// No description provided for @studyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studyContinue;

  /// No description provided for @studyNextSecond.
  ///
  /// In en, this message translates to:
  /// **'Next question in one second'**
  String get studyNextSecond;

  /// No description provided for @studyComplete.
  ///
  /// In en, this message translates to:
  /// **'Self-check complete'**
  String get studyComplete;

  /// No description provided for @studyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get studyRetry;

  /// No description provided for @studyBackArticle.
  ///
  /// In en, this message translates to:
  /// **'Back to article'**
  String get studyBackArticle;

  /// No description provided for @studyMissing.
  ///
  /// In en, this message translates to:
  /// **'Article not found'**
  String get studyMissing;

  /// No description provided for @studyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load study materials'**
  String get studyLoadError;

  /// No description provided for @studyReadingMinutes.
  ///
  /// In en, this message translates to:
  /// **'≈ {minutes} min read'**
  String studyReadingMinutes(int minutes);

  /// No description provided for @studyScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total}'**
  String studyScore(int correct, int total);

  /// No description provided for @feedbackDeleteReport.
  ///
  /// In en, this message translates to:
  /// **'Delete report?'**
  String get feedbackDeleteReport;

  /// No description provided for @feedbackCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get feedbackCancel;

  /// No description provided for @feedbackDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get feedbackDelete;

  /// No description provided for @feedbackReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get feedbackReport;

  /// No description provided for @feedbackScreenshotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Screenshot unavailable'**
  String get feedbackScreenshotUnavailable;

  /// No description provided for @feedbackClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get feedbackClose;

  /// No description provided for @feedbackAllQuizzes.
  ///
  /// In en, this message translates to:
  /// **'All quizzes'**
  String get feedbackAllQuizzes;

  /// No description provided for @feedbackReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get feedbackReports;

  /// No description provided for @feedbackRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get feedbackRefresh;

  /// No description provided for @feedbackLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get feedbackLogout;

  /// No description provided for @feedbackOperatorToken.
  ///
  /// In en, this message translates to:
  /// **'Operator token'**
  String get feedbackOperatorToken;

  /// No description provided for @feedbackSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get feedbackSignIn;

  /// No description provided for @feedbackOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get feedbackOpen;

  /// No description provided for @feedbackResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get feedbackResolved;

  /// No description provided for @feedbackAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedbackAll;

  /// No description provided for @feedbackOperationFailedCheckTheTokenAndRetry.
  ///
  /// In en, this message translates to:
  /// **'Operation failed. Check the token and retry.'**
  String get feedbackOperationFailedCheckTheTokenAndRetry;

  /// No description provided for @feedbackNoReports.
  ///
  /// In en, this message translates to:
  /// **'No reports'**
  String get feedbackNoReports;

  /// No description provided for @feedbackResolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get feedbackResolve;

  /// No description provided for @feedbackReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get feedbackReopen;

  /// No description provided for @feedbackPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get feedbackPrevious;

  /// No description provided for @feedbackNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get feedbackNext;

  /// No description provided for @feedbackSendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSendFeedback;

  /// No description provided for @feedbackThankYouForYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback'**
  String get feedbackThankYouForYourFeedback;

  /// No description provided for @feedbackFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackFeedback;

  /// No description provided for @feedbackApplicationProblem.
  ///
  /// In en, this message translates to:
  /// **'Application problem'**
  String get feedbackApplicationProblem;

  /// No description provided for @feedbackQuestionProblem.
  ///
  /// In en, this message translates to:
  /// **'Question problem'**
  String get feedbackQuestionProblem;

  /// No description provided for @feedbackSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackSuggestion;

  /// No description provided for @feedbackComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get feedbackComment;

  /// No description provided for @feedbackAttachScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Attach screenshot'**
  String get feedbackAttachScreenshot;

  /// No description provided for @feedbackScreenshotIncluded.
  ///
  /// In en, this message translates to:
  /// **'A screenshot will be attached.'**
  String get feedbackScreenshotIncluded;

  /// No description provided for @feedbackScreenshotUnavailableYouCanSendAComment.
  ///
  /// In en, this message translates to:
  /// **'Screenshot unavailable. You can send a comment.'**
  String get feedbackScreenshotUnavailableYouCanSendAComment;

  /// No description provided for @feedbackCouldNotSendYourTextIsSavedPleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Your text is saved — please retry.'**
  String get feedbackCouldNotSendYourTextIsSavedPleaseRetry;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @uiTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get uiTopics;

  /// No description provided for @uiAtlases.
  ///
  /// In en, this message translates to:
  /// **'Atlases'**
  String get uiAtlases;

  /// No description provided for @uiStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get uiStudy;

  /// No description provided for @uiHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get uiHistory;

  /// No description provided for @uiAthletes.
  ///
  /// In en, this message translates to:
  /// **'Athletes'**
  String get uiAthletes;

  /// No description provided for @uiNationalTeams.
  ///
  /// In en, this message translates to:
  /// **'National teams'**
  String get uiNationalTeams;

  /// No description provided for @uiClubsAndVenues.
  ///
  /// In en, this message translates to:
  /// **'Clubs and venues'**
  String get uiClubsAndVenues;

  /// No description provided for @uiCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get uiCollections;

  /// No description provided for @uiQuickPlay.
  ///
  /// In en, this message translates to:
  /// **'Quick play'**
  String get uiQuickPlay;

  /// No description provided for @uiSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get uiSearchResults;

  /// No description provided for @uiSearchTopicsAtlasesAndGames.
  ///
  /// In en, this message translates to:
  /// **'Search topics, atlases and games'**
  String get uiSearchTopicsAtlasesAndGames;

  /// No description provided for @uiSearchThisTopic.
  ///
  /// In en, this message translates to:
  /// **'Search this topic'**
  String get uiSearchThisTopic;

  /// No description provided for @uiClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get uiClear;

  /// No description provided for @uiSportDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Sport discipline'**
  String get uiSportDiscipline;

  /// No description provided for @uiAllDisciplines.
  ///
  /// In en, this message translates to:
  /// **'All disciplines'**
  String get uiAllDisciplines;

  /// No description provided for @uiAllTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get uiAllTopics;

  /// No description provided for @uiTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get uiTags;

  /// No description provided for @uiPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get uiPractice;

  /// No description provided for @uiTheory.
  ///
  /// In en, this message translates to:
  /// **'Theory'**
  String get uiTheory;

  /// No description provided for @uiSubtopic.
  ///
  /// In en, this message translates to:
  /// **'Subtopic'**
  String get uiSubtopic;

  /// No description provided for @uiAllSubtopics.
  ///
  /// In en, this message translates to:
  /// **'All subtopics'**
  String get uiAllSubtopics;

  /// No description provided for @uiFlags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get uiFlags;

  /// No description provided for @uiSongs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get uiSongs;

  /// No description provided for @uiChildhood.
  ///
  /// In en, this message translates to:
  /// **'Childhood'**
  String get uiChildhood;

  /// No description provided for @uiChooseATopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get uiChooseATopic;

  /// No description provided for @uiQuizByTags.
  ///
  /// In en, this message translates to:
  /// **'Quiz by tags'**
  String get uiQuizByTags;

  /// No description provided for @uiMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get uiMore;

  /// No description provided for @uiCatalogFilters.
  ///
  /// In en, this message translates to:
  /// **'Catalog filters'**
  String get uiCatalogFilters;

  /// No description provided for @uiSessionAndSettings.
  ///
  /// In en, this message translates to:
  /// **'Session and settings'**
  String get uiSessionAndSettings;

  /// No description provided for @uiMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get uiMap;

  /// No description provided for @uiLoadingMoreTopics.
  ///
  /// In en, this message translates to:
  /// **'Loading more topics…'**
  String get uiLoadingMoreTopics;

  /// No description provided for @uiRetryLoadingMoreQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Retry loading more quizzes'**
  String get uiRetryLoadingMoreQuizzes;

  /// No description provided for @uiNoGamesMatchYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No games match your search'**
  String get uiNoGamesMatchYourSearch;

  /// No description provided for @uiChooseAChapter.
  ///
  /// In en, this message translates to:
  /// **'Choose a chapter'**
  String get uiChooseAChapter;

  /// No description provided for @uiNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get uiNoMatches;

  /// No description provided for @uiFindAChapter.
  ///
  /// In en, this message translates to:
  /// **'Find a chapter'**
  String get uiFindAChapter;

  /// No description provided for @uiFullQuiz.
  ///
  /// In en, this message translates to:
  /// **'Full quiz'**
  String get uiFullQuiz;

  /// No description provided for @uiShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get uiShuffle;

  /// No description provided for @uiExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get uiExpert;

  /// No description provided for @uiUnrated.
  ///
  /// In en, this message translates to:
  /// **'Unrated'**
  String get uiUnrated;

  /// No description provided for @uiChaptersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String uiChaptersCount(int count);

  /// No description provided for @uiQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String uiQuestionsCount(int count);

  /// No description provided for @uiLanguageAndTheme.
  ///
  /// In en, this message translates to:
  /// **'Language and theme'**
  String get uiLanguageAndTheme;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
