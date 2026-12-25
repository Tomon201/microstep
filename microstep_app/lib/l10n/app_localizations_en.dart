// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MicroStep';

  @override
  String get navCourses => 'Courses';

  @override
  String get navProfile => 'Profile';

  @override
  String get navFolders => 'Folders';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get continueLearning => 'Continue';

  @override
  String get mistakesWorkoutTitle => 'Mistakes Workout';

  @override
  String get mistakesEmptyTitle => 'No mistakes, great job!';

  @override
  String get mistakesEmptySubtitle =>
      'Keep completing 5-minute lessons and flashcard decks.';

  @override
  String get topCoursesTitle => 'Top Courses';

  @override
  String get coursesEmptyTitle => 'No courses found yet';

  @override
  String get coursesEmptyCta => 'Create Course';

  @override
  String get foldersEmptyTitle => 'No folders yet';

  @override
  String get foldersEmptyCta => 'Create Folder';

  @override
  String get favoritesEmptyTitle => 'No favorite terms yet';

  @override
  String get reviewsEmptyTitle => 'No reviews yet. Be the first!';

  @override
  String get saveLessonTermsToCards => 'Save lesson terms to flashcards';

  @override
  String get repeatHardTerms => 'Repeat hard terms';

  @override
  String get studyAllTerms => 'Study all terms';

  @override
  String get studyOnlyFavorites => 'Favorites only';

  @override
  String get modeFlashcards => 'Flashcards';

  @override
  String get modeLearn => 'Learn';

  @override
  String get modeMatch => 'Match';

  @override
  String get modeTest => 'Test';

  @override
  String get masteryNew => 'New';

  @override
  String get masteryLearning => 'In progress';

  @override
  String get masteryMastered => 'Mastered';

  @override
  String get aiStepPlanning => 'Planning course…';

  @override
  String get aiStepWritingLessons => 'Writing lessons 1–5…';

  @override
  String get aiStepDone => 'Done';

  @override
  String get retryAction => 'Retry';

  @override
  String get errorNetwork =>
      'No internet connection. Downloaded courses and flashcards remain available.';

  @override
  String get errorServerColdStart =>
      'Server is waking up or temporarily unavailable. Please try again.';

  @override
  String get errorAiInvalidResponse =>
      'Could not parse AI response. Try refining the topic.';

  @override
  String get errorUnauthorized => 'Session expired. Please sign in again.';

  @override
  String get authSubtitle => '5-minute lessons, AI courses & flashcard decks';

  @override
  String get authLoginTab => 'Sign In';

  @override
  String get authRegisterTab => 'Sign Up';

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authDisplayNameLabel => 'Display name (optional)';

  @override
  String get authEmailOptionalLabel => 'Recovery email (optional)';

  @override
  String get authLoginButton => 'Sign In';

  @override
  String get authRegisterButton => 'Create Account';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetPasswordTitle => 'Reset Password';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authSendResetToken => 'Send reset code';

  @override
  String get authResetTokenLabel => 'Reset code';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authResetPasswordButton => 'Reset Password';

  @override
  String get authFieldRequired => 'This field is required';

  @override
  String get authPasswordTooShort => 'Minimum 6 characters';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonDone => 'Done';

  @override
  String get commonNext => 'Next';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonCheck => 'Check';

  @override
  String get commonSearch => 'Search…';

  @override
  String get commonPublic => 'Public';

  @override
  String get commonPrivate => 'Private';

  @override
  String get commonFree => 'Free';

  @override
  String get commonCoinsShort => 'coins';

  @override
  String get commonMinutesShort => 'min';

  @override
  String commonLessonsCount(int count) {
    return '$count les.';
  }

  @override
  String commonTermsCount(int count) {
    return '$count terms';
  }

  @override
  String commonModulesCount(int count) {
    return '$count mod.';
  }

  @override
  String commonLevelShort(int level) {
    return 'Lv. $level';
  }

  @override
  String commonXpAwarded(int xp) {
    return '+$xp XP';
  }

  @override
  String get coursesAllTitle => 'All Courses';

  @override
  String get coursesSearchHint => 'Search courses…';

  @override
  String get coursesSortNewest => 'Newest';

  @override
  String get coursesSortTop => 'Top Rated';

  @override
  String get coursesSortFree => 'Free';

  @override
  String get coursesFilterMine => 'Mine';

  @override
  String get coursesCreateManual => 'Create Course Manually';

  @override
  String get coursesCreateWithAi => 'Generate Course with AI';

  @override
  String get coursesAiBadge => 'AI';

  @override
  String get coursesOfflineBadge => 'Offline';

  @override
  String coursesPendingMistakes(int count) {
    return '$count mistakes ready: 2-min quick workout';
  }

  @override
  String get coursesOpenButton => 'Open';

  @override
  String get coursesEnrollButton => 'Enroll in Course';

  @override
  String get coursesEnrolledLabel => 'Enrolled';

  @override
  String get coursesDownloadOffline => 'Save Offline';

  @override
  String get coursesDownloadedOffline => 'Available Offline';

  @override
  String get coursesLessonsSection => 'Course Lessons';

  @override
  String get coursesNoLessonsYet => 'No lessons in this course yet';

  @override
  String get coursesReviewsSection => 'Ratings & Reviews';

  @override
  String get coursesWriteReview => 'Write a Review';

  @override
  String get coursesEditReview => 'Edit Review';

  @override
  String get coursesReviewHint => 'Share your thoughts about this course…';

  @override
  String get coursesSubmitReview => 'Submit Review';

  @override
  String coursesAuthorPrefix(String name) {
    return 'By $name';
  }

  @override
  String coursesProgressLabel(int percent) {
    return 'Progress: $percent%';
  }

  @override
  String get difficultyBeginner => 'Beginner';

  @override
  String get difficultyIntermediate => 'Intermediate';

  @override
  String get difficultyAdvanced => 'Advanced';

  @override
  String get lessonTheoryTitle => 'Theory';

  @override
  String get lessonKeyTermsTitle => 'Key Lesson Terms';

  @override
  String get lessonStartQuiz => 'Start Quiz';

  @override
  String get lessonCompleteWithoutQuiz => 'Complete Lesson';

  @override
  String lessonQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get lessonTypeAnswerHint => 'Type your answer…';

  @override
  String get lessonCorrectFeedback => 'Correct!';

  @override
  String lessonWrongFeedback(String answer) {
    return 'Incorrect. Correct answer: $answer';
  }

  @override
  String get lessonCompletedTitle => 'Lesson Completed!';

  @override
  String lessonScoreLabel(int score, int maxScore) {
    return 'Score: $score / $maxScore';
  }

  @override
  String lessonMistakesRecorded(int count) {
    return 'Mistakes added to workout: $count';
  }

  @override
  String lessonTermsExportedSuccess(String title) {
    return 'Terms saved to module \"$title\"';
  }

  @override
  String get lessonModuleTitleHint => 'New flashcard module title';

  @override
  String get lessonBackToCourse => 'Back to Course';

  @override
  String get courseEditorTitle => 'Create Course';

  @override
  String get courseTitleLabel => 'Course title';

  @override
  String get courseDescriptionLabel => 'Description';

  @override
  String get courseCoverUrlLabel => 'Cover URL (optional)';

  @override
  String get courseCategoryLabel => 'Category';

  @override
  String get courseTagsLabel => 'Tags (comma-separated)';

  @override
  String get courseDifficultyLabel => 'Difficulty';

  @override
  String get coursePriceCoinsLabel => 'Price (coins, 0 = free)';

  @override
  String get coursePublicSwitch => 'Make course public';

  @override
  String get courseAddLessonButton => 'Add Lesson';

  @override
  String get coursePublishButton => 'Save Course';

  @override
  String get lessonEditorTitle => 'Lesson';

  @override
  String get lessonTitleLabel => 'Lesson title';

  @override
  String get lessonMinutesLabel => 'Duration (min)';

  @override
  String get lessonTheoryLabel => 'Theory text (Markdown)';

  @override
  String get lessonQuizzesSection => 'Quiz Questions';

  @override
  String get lessonAddQuizButton => 'Add Question';

  @override
  String get lessonQuizPromptLabel => 'Question prompt';

  @override
  String get lessonQuizTypeLabel => 'Question type';

  @override
  String get lessonQuizTypeSingle => 'Single choice';

  @override
  String get lessonQuizTypeMultiple => 'Multiple choice';

  @override
  String get lessonQuizTypeTrueFalse => 'True / False';

  @override
  String get lessonQuizTypeText => 'Text input';

  @override
  String get lessonQuizOptionsLabel => 'Options (one per line)';

  @override
  String get lessonQuizCorrectIndexLabel => 'Correct option number (1-based)';

  @override
  String get lessonQuizCorrectTextLabel => 'Correct answer';

  @override
  String get lessonQuizExplanationLabel => 'Explanation (optional)';

  @override
  String get lessonAddTermButton => 'Add Term';

  @override
  String get lessonTermLabel => 'Term';

  @override
  String get lessonDefinitionLabel => 'Definition';

  @override
  String get aiCourseTitle => 'Generate Course with AI';

  @override
  String get aiTopicLabel => 'Course topic';

  @override
  String get aiTopicHint => 'e.g. Flutter BLoC Fundamentals';

  @override
  String get aiLanguageLabel => 'Course language';

  @override
  String get aiLessonsCountLabel => 'Number of lessons';

  @override
  String get aiExtraPromptLabel => 'Extra instructions (optional)';

  @override
  String get aiNotesLabel => 'Source notes (optional)';

  @override
  String aiCostNotice(int coins) {
    return 'Generation cost: $coins coins';
  }

  @override
  String get aiGenerateButton => 'Generate Course';

  @override
  String get aiPreviewTitle => 'Course Preview';

  @override
  String get aiPreviewHint =>
      'You can edit the title, description, and lessons before saving.';

  @override
  String get aiSaveCourseButton => 'Save Course';

  @override
  String get foldersTabMy => 'My Folders';

  @override
  String get foldersTabPublic => 'Public';

  @override
  String get foldersSearchHint => 'Search folders…';

  @override
  String get foldersCreateFolder => 'New Folder';

  @override
  String get foldersCreateModule => 'New Module';

  @override
  String get foldersTitleLabel => 'Folder name';

  @override
  String get foldersDescriptionLabel => 'Description';

  @override
  String get foldersSaveAction => 'Save to Mine';

  @override
  String get foldersSavedLabel => 'Saved';

  @override
  String get foldersModulesSection => 'Modules in Folder';

  @override
  String get foldersNoModulesYet => 'No modules in this folder yet';

  @override
  String get moduleTitleLabel => 'Module title';

  @override
  String get moduleDescriptionLabel => 'Module description';

  @override
  String get moduleDisplaySettings => 'Display settings';

  @override
  String get moduleShowTermFirst => 'Term first';

  @override
  String get moduleShowDefFirst => 'Definition first';

  @override
  String get moduleShuffleTerms => 'Shuffle order';

  @override
  String get moduleAddTerm => 'Add Term';

  @override
  String get moduleSmartImport => 'Smart Import';

  @override
  String get moduleTermsSection => 'Terms';

  @override
  String get moduleNoTermsYet => 'No terms in this module yet';

  @override
  String get moduleTapToFlip => 'Tap card to flip';

  @override
  String get moduleFrontSide => 'Term';

  @override
  String get moduleBackSide => 'Definition';

  @override
  String get moduleStillLearning => 'Still Learning';

  @override
  String get moduleKnowIt => 'Know It';

  @override
  String get moduleMatchInstruction => 'Match terms with their definitions';

  @override
  String get moduleSessionFinished => 'Study Session Complete!';

  @override
  String moduleLearnedCount(int count) {
    return 'Learned: $count';
  }

  @override
  String moduleMistakesCount(int count) {
    return 'Mistakes: $count';
  }

  @override
  String get moduleBackToModule => 'Back to Module';

  @override
  String get smartImportTitle => 'Smart Word Import';

  @override
  String get smartImportPasteLabel => 'Paste your terms text';

  @override
  String get smartImportPasteHint =>
      'Example:\napple[niko]яблоко\nbook[niko]книга';

  @override
  String get smartImportTermDelimiter => 'Term & definition delimiter';

  @override
  String get smartImportCardDelimiter => 'Card delimiter (newline by default)';

  @override
  String get smartImportReplaceSwitch => 'Replace existing terms';

  @override
  String smartImportPreviewCount(int count) {
    return 'Parsed cards: $count';
  }

  @override
  String smartImportSkippedCount(int count) {
    return 'Skipped lines: $count';
  }

  @override
  String smartImportCommitButton(int count) {
    return 'Import ($count)';
  }

  @override
  String get mistakesSourceLesson => 'From Lesson';

  @override
  String get mistakesSourceFlashcard => 'From Flashcards';

  @override
  String mistakesEstimatedTime(int minutes, int count) {
    return '~$minutes min · Left: $count';
  }

  @override
  String get mistakesCompletedTitle => 'Mistakes Fixed!';

  @override
  String mistakesResolvedCount(int count) {
    return 'Resolved: $count';
  }

  @override
  String mistakesRemainingCount(int count) {
    return 'Still unresolved: $count';
  }

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileDisplayNameLabel => 'Display Name';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileAvatarUrlLabel => 'Avatar URL';

  @override
  String get profileStreakTitle => 'Streak';

  @override
  String profileStreakDays(int days) {
    return '$days d.';
  }

  @override
  String profileLongestStreak(int days) {
    return 'Best: $days d.';
  }

  @override
  String get profileBalanceTitle => 'Balance';

  @override
  String get profileGetCoinsButton => 'Get Coins';

  @override
  String get profileHeatmapTitle => 'Activity';

  @override
  String get profileHeatmapLess => 'Less';

  @override
  String get profileHeatmapMore => 'More';

  @override
  String profileHeatmapDayDetails(String date, int lessons, int cards, int xp) {
    return '$date: $lessons lessons, $cards cards, +$xp XP';
  }

  @override
  String get profileStatsTitle => 'Statistics';

  @override
  String get profileStatStudyDays => 'Study Days';

  @override
  String get profileStatLessons => 'Lessons';

  @override
  String get profileStatCards => 'Cards';

  @override
  String get profileStatMistakesFixed => 'Mistakes Fixed';

  @override
  String get profileStatMinutes => 'Minutes';

  @override
  String get profileCreatedCoursesTitle => 'Created Courses';

  @override
  String get profileEnrolledCoursesTitle => 'Enrolled Courses';

  @override
  String get profileNoCoursesYet => 'Nothing here yet';

  @override
  String get walletTitle => 'In-App Currency';

  @override
  String get walletCurrentBalance => 'Current Balance';

  @override
  String get walletSimulatedNote =>
      'Simulated purchase: no real payment is charged (MVP).';

  @override
  String get walletPackSmall => 'Starter Pack (+100)';

  @override
  String get walletPackMedium => 'Standard Pack (+300)';

  @override
  String get walletPackLarge => 'Max Pack (+1000)';

  @override
  String get walletTransactionsTitle => 'Recent Transactions';

  @override
  String get walletNoTransactions => 'No transactions yet';

  @override
  String walletPurchasedSuccess(int coins) {
    return 'Added +$coins coins';
  }

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsRemindersSection => 'Study Reminders';

  @override
  String get settingsRemindersToggle => 'Daily reminder';

  @override
  String get settingsReminderTimeLabel => 'Reminder time';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsBindEmailButton => 'Bind Email';

  @override
  String settingsEmailBound(String email) {
    return 'Email: $email';
  }

  @override
  String get settingsLogoutButton => 'Sign Out';

  @override
  String get settingsOfflineSection => 'Offline Access';

  @override
  String get settingsOfflineDownloadToggle => 'Download courses for offline';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStartButton => 'Get Started';

  @override
  String get onboardingSlide1Title => 'Turn learning into a habit';

  @override
  String get onboardingSlide1Subtitle =>
      'Short 5-minute micro-lessons without long lectures or overload.';

  @override
  String get onboardingSlide2Title => 'Flashcards & smart terms';

  @override
  String get onboardingSlide2Subtitle =>
      'Save lesson terms to flashcards, practice in 4 modes, and fix mistakes in 2 minutes.';

  @override
  String get onboardingSlide3Title => 'AI assistant & daily streak';

  @override
  String get onboardingSlide3Subtitle =>
      'Generate courses on any topic with AI and track your streak on the activity heatmap.';

  @override
  String get authLoginOrEmailLabel => 'Username or email';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authUsernameInvalidFormat =>
      'Only Latin letters, digits, dot, dash, or _';

  @override
  String get authOrDivider => 'or';

  @override
  String get authContinueAsGuest => 'Continue as guest';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authHaveAccountPrompt => 'Already have an account?';

  @override
  String get authSwitchToRegister => 'Sign Up';

  @override
  String get authSwitchToLogin => 'Sign In';

  @override
  String get authGuestBadge => 'Guest Mode';

  @override
  String get mediaPickGalleryOrFile => 'Choose photo from device';

  @override
  String get mediaPickCamera => 'Take a photo';

  @override
  String get mediaEnterUrlAction => 'Enter image URL';

  @override
  String get mediaUploading => 'Uploading image…';

  @override
  String get mediaUploadSuccess => 'Image uploaded';

  @override
  String get mediaRemoveImage => 'Remove image';

  @override
  String get walletConditionalDisclaimer =>
      'Prices are simulated. This is in-app currency; no real money is charged.';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name!';
  }

  @override
  String get homeGreetingSubtitle => '5 minutes a day to master a new skill';

  @override
  String get homeNotificationsTooltip => 'Study reminders';

  @override
  String get homeRemindersDisabledNote => 'Daily reminders are turned off';

  @override
  String get homeOpenSettingsAction => 'Open Settings';

  @override
  String get continueLearningFull => 'Continue learning';

  @override
  String get quickActionContinue => 'Continue';

  @override
  String get quickActionCreateAi => 'Create with AI';

  @override
  String get quickActionCreateCourse => 'Create course';

  @override
  String get quickActionImportWords => 'Import words';

  @override
  String get quickActionNoContinueCourse =>
      'Open any course from the catalog to get started';

  @override
  String get quickImportDialogTitle => 'Quick word import';

  @override
  String get quickImportStartAction => 'Import';

  @override
  String get quickImportOpenFolders => 'Open folders';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryProgramming => 'Programming';

  @override
  String get categoryLanguages => 'Languages';

  @override
  String get categoryDesign => 'Design';

  @override
  String get categoryBusiness => 'Business';

  @override
  String get categoryScience => 'Science';

  @override
  String get coursesFilterBookmarked => 'Bookmarked';

  @override
  String get coursesResetFilters => 'Reset filters';

  @override
  String get coursesLoadMore => 'Load more';

  @override
  String get coursesBookmarkAdd => 'Add bookmark';

  @override
  String get coursesBookmarkRemove => 'Remove bookmark';

  @override
  String get coursesBookmarkedSuccess => 'Course added to bookmarks';

  @override
  String get coursesUnbookmarkedSuccess => 'Course removed from bookmarks';

  @override
  String get walletTopUpBannerTitle => 'Top up balance';

  @override
  String get walletTopUpButton => 'Top up';

  @override
  String get courseShareAction => 'Share';

  @override
  String get courseShareSheetTitle => 'Share course';

  @override
  String get courseShareCopyButton => 'Copy summary';

  @override
  String get courseShareCopied => 'Course summary copied';

  @override
  String get courseProgressTitle => 'Course progress';

  @override
  String courseProgressLessonsRatio(int completed, int total) {
    return '$completed of $total lessons';
  }

  @override
  String get courseTabAbout => 'About';

  @override
  String get courseTabLessons => 'Lessons';

  @override
  String get courseTabReviews => 'Reviews';

  @override
  String get courseStartButton => 'Start course';

  @override
  String get courseContinueButton => 'Continue course';

  @override
  String get courseAboutDescriptionTitle => 'Course description';

  @override
  String get courseAboutNoDescription =>
      'The author hasn\'t added a detailed description yet.';

  @override
  String get courseAboutTagsTitle => 'Tags';

  @override
  String get courseAboutDetailsTitle => 'Course overview';

  @override
  String courseEnrolledStudents(int count) {
    return '$count students';
  }

  @override
  String get courseOtherLessonsModule => 'Additional lessons';

  @override
  String get lessonTypeTheory => 'Theory';

  @override
  String get lessonTypePractice => 'Practice';

  @override
  String get lessonTypeQuiz => 'Quiz';

  @override
  String get courseEnrolledSuccess => 'Enrolled in course!';

  @override
  String get courseOfflineSavedSuccess => 'Course saved for offline use';

  @override
  String get courseOfflineRemovedSuccess =>
      'Course removed from offline storage';

  @override
  String get courseReviewSubmittedSuccess => 'Review published!';

  @override
  String get courseReviewDeletedSuccess => 'Your review was deleted';

  @override
  String lessonStepProgress(int current, int total) {
    return 'Lesson $current of $total';
  }

  @override
  String get lessonEmptyContentTitle => 'This lesson has no content yet';

  @override
  String get lessonExamplesTitle => 'Examples';

  @override
  String get lessonExampleDefaultTitle => 'Example';

  @override
  String get lessonCopyCodeTooltip => 'Copy code';

  @override
  String get lessonCodeCopied => 'Code copied';

  @override
  String get lessonMatchingTitle => 'Match pairs';

  @override
  String get lessonMatchingInstruction => 'Match each term with its definition';

  @override
  String get lessonMatchingWrongFeedback =>
      'Some pairs are matched incorrectly';

  @override
  String get lessonQuizTypeMatching => 'Matching pairs';

  @override
  String get lessonQuizTypeSelfCheck => 'Free answer (self-check)';

  @override
  String get lessonSelfCheckHint => 'Write your answer in your own words…';

  @override
  String get lessonShowReferenceAnswer => 'Show reference answer';

  @override
  String get lessonReferenceAnswerLabel => 'Reference answer';

  @override
  String get lessonYourAnswerLabel => 'Your answer';

  @override
  String get lessonSelfCheckPrompt => 'Compare your answer with the reference:';

  @override
  String get lessonSelfCheckCorrectBtn => 'I answered correctly';

  @override
  String get lessonSelfCheckWrongBtn => 'I made a mistake';

  @override
  String get courseCompletedTitle => 'Course completed!';

  @override
  String courseCompletedSubtitle(String title) {
    return 'Great job! You completed \"$title\"';
  }

  @override
  String get lessonAccuracyLabel => 'Accuracy';

  @override
  String lessonCorrectAnswersCount(int score, int maxScore) {
    return '$score of $maxScore';
  }

  @override
  String get lessonCorrectAnswersSubtitle => 'Correct answers';

  @override
  String get lessonTheoryCompletedLabel => 'Theory studied';

  @override
  String get lessonTimeSpentSubtitle => 'Time spent';

  @override
  String get lessonYourRewardTitle => 'Your reward';

  @override
  String lessonCoinsTengeEarned(int coins) {
    return '+$coins ₸';
  }

  @override
  String lessonStreakBonusLabel(int coins) {
    return 'Streak bonus +$coins ₸';
  }

  @override
  String get lessonRepeatNoCoinsNote => 'Lesson replay';

  @override
  String get lessonLevelUpBadge => 'Level up!';

  @override
  String lessonUnlockedBadgeLabel(String title) {
    return 'Badge \"$title\"';
  }

  @override
  String get lessonStatsSectionTitle => 'Statistics';

  @override
  String get lessonCurrentStreakLabel => 'Current streak';

  @override
  String get lessonCourseProgressLabel => 'Course progress';

  @override
  String get lessonNextLessonButton => 'Next lesson';

  @override
  String get lessonToCourseButton => 'To course';

  @override
  String lessonPracticeMistakesButton(int count) {
    return 'Practice mistakes ($count)';
  }

  @override
  String mistakesPreviousAnswerLabel(String answer) {
    return 'Your previous answer: $answer';
  }

  @override
  String mistakesRepeatCountBadge(int count) {
    return '×$count';
  }

  @override
  String get categoryGeneral => 'General';

  @override
  String get aiGenHeroSubtitle =>
      'Describe a topic: AI will build a micro-course with theory, examples, and tasks';

  @override
  String get aiGenGoalsLabel => 'Learning goals';

  @override
  String get aiGenGoalsMultiHint => 'Select multiple';

  @override
  String get aiGoalUnderstandTopic => 'Understand the topic';

  @override
  String get aiGoalPractice => 'More practice';

  @override
  String get aiGoalExamPrep => 'Exam prep';

  @override
  String get aiGoalVocabulary => 'Terms & vocabulary';

  @override
  String get aiGenDurationLabel => 'Duration';

  @override
  String get aiGenFormatLabel => 'Format';

  @override
  String aiGenFormatValue(int count) {
    return '$count micro-lessons + quizzes';
  }

  @override
  String get aiGenExtraSection => 'Extra instructions & file';

  @override
  String get aiGenAttachFile => 'Attach notes (.txt, .md, .csv)';

  @override
  String get aiGenCostLabel => 'Generation cost';

  @override
  String get aiGenBalanceLabel => 'Your balance';

  @override
  String aiGenInsufficientCoins(int cost, int balance) {
    return 'Not enough coins: ₸$cost required, balance is ₸$balance';
  }

  @override
  String get aiGenTopUpAction => 'Top up';

  @override
  String get aiGenPrivateNote =>
      'The course will be saved as private. You can publish it later';

  @override
  String get aiGenStepAnalyze => 'Analyzing the topic';

  @override
  String get aiGenStepStructure => 'Building course structure';

  @override
  String get aiGenStepMaterials => 'Creating lessons and examples';

  @override
  String get aiGenStepQuiz => 'Preparing tasks and quizzes';

  @override
  String get aiGenGeneratingTitle => 'Generating your course…';

  @override
  String get aiGenGeneratingSubtitle => 'This usually takes 15–40 seconds';

  @override
  String get aiGenErrorTitle => 'Could not generate course';

  @override
  String get aiGenSaveErrorHint =>
      'The course was generated, but saving it failed. Please try saving again.';

  @override
  String get builderTitle => 'Course Builder';

  @override
  String get builderDefaultModuleTitle => 'Main module';

  @override
  String get builderUntitledCourse => 'Untitled course';

  @override
  String get builderTabStructure => 'Structure';

  @override
  String get builderTabSettings => 'Settings';

  @override
  String get builderTabPreview => 'Preview';

  @override
  String get builderSaveDraft => 'Save draft';

  @override
  String get builderPublish => 'Publish';

  @override
  String get builderSaveChanges => 'Save changes';

  @override
  String get builderDraftSaved => 'Course draft saved';

  @override
  String get builderChangesSaved => 'Course changes saved';

  @override
  String get builderPublished => 'Course published!';

  @override
  String get builderErrTitleTooShort =>
      'Enter a course title (at least 2 characters)';

  @override
  String get builderErrNoLessons => 'Add at least one lesson before publishing';

  @override
  String get builderErrSave => 'Failed to save course';

  @override
  String get builderModuleNameLabel => 'Module name';

  @override
  String get builderAddModule => 'Add module';

  @override
  String builderNewModuleDefault(int number) {
    return 'Module $number';
  }

  @override
  String get builderModuleRename => 'Rename module';

  @override
  String get builderMoveUp => 'Move up';

  @override
  String get builderMoveDown => 'Move down';

  @override
  String builderDeleteModuleConfirm(String title) {
    return 'Delete module \"$title\" and all its lessons?';
  }

  @override
  String builderDeleteLessonConfirm(String title) {
    return 'Delete lesson \"$title\"?';
  }

  @override
  String get builderLessonMoveTo => 'Move to module';

  @override
  String get builderDiscardTitle => 'Discard changes?';

  @override
  String get builderDiscardMessage =>
      'Unsaved changes to this course will be lost.';

  @override
  String get builderDiscardConfirm => 'Discard';

  @override
  String get builderKeepEditing => 'Keep editing';

  @override
  String get builderEmptyTitle => 'No modules yet';

  @override
  String get builderEmptySubtitle =>
      'Create your first module and add micro-lessons to it';

  @override
  String get builderModulesTitle => 'Course curriculum';

  @override
  String get builderModuleNoLessons => 'No lessons in this module yet';

  @override
  String get builderCoverLabel => 'Course cover';

  @override
  String get builderPublicHint => 'Visible to other learners in the catalog';

  @override
  String get builderStatusDraft => 'Draft';

  @override
  String get builderStatusPublished => 'Published';

  @override
  String get lessonBlockExample => 'Code example';

  @override
  String get lessonBlockKeyTerm => 'Key term';

  @override
  String get lessonExampleTitleLabel => 'Example title';

  @override
  String get lessonExampleLanguageLabel => 'Language (e.g. python, dart)';

  @override
  String get lessonExampleCodeLabel => 'Code snippet';

  @override
  String get lessonExampleExplanationLabel => 'Explanation';

  @override
  String lessonBlockOptionsCount(int count) {
    return '$count options';
  }

  @override
  String lessonBlockPairsCount(int count) {
    return '$count pairs';
  }

  @override
  String get lessonEditorTypeLabel => 'Lesson type';

  @override
  String get lessonEditorContentTitle => 'Theory (Markdown)';

  @override
  String get lessonToolbarCode => 'Code block';

  @override
  String get lessonToolbarList => 'List';

  @override
  String get lessonEditorTheoryHint =>
      'Briefly explain the lesson topic (3–5 min read)…';

  @override
  String get lessonEditorImagesTitle => 'Images';

  @override
  String get lessonEditorBlocksTitle => 'Tasks, examples & terms';

  @override
  String get lessonEditorNoBlocks =>
      'Add quizzes, matching pairs, free-answer tasks, examples, or key terms';

  @override
  String get lessonEditorAddBlock => 'Add block';

  @override
  String get lessonEditorSaveLesson => 'Save lesson';

  @override
  String get taskEditorTitle => 'Task Editor';

  @override
  String get taskTypeQuiz => 'Quiz';

  @override
  String get taskTypeMatching => 'Matching';

  @override
  String get taskTypeFreeAnswer => 'Free answer';

  @override
  String get taskQuestionLabel => 'Question';

  @override
  String get taskInstructionLabel => 'Task instruction';

  @override
  String get taskMultipleCorrectSwitch => 'Multiple correct answers';

  @override
  String get taskMarkCorrectTooltip => 'Mark as correct';

  @override
  String taskOptionLabel(int number) {
    return 'Option $number';
  }

  @override
  String get taskAddOption => 'Add option';

  @override
  String get taskPairLeftLabel => 'Left (term)';

  @override
  String get taskPairRightLabel => 'Right (match)';

  @override
  String get taskAddPair => 'Add pair';

  @override
  String get taskReferenceLabel => 'Reference answer';

  @override
  String get taskAutoCheckSwitch => 'Auto-check exact match';

  @override
  String get taskAutoCheckHint =>
      'Otherwise the learner compares their answer (self-check)';

  @override
  String get taskErrQuestion => 'Enter a question (at least 2 characters)';

  @override
  String get taskErrOptions => 'Fill in at least 2 answer options';

  @override
  String get taskErrCorrect => 'Mark at least one correct option';

  @override
  String get taskErrPairs => 'Fill in at least 2 matching pairs';

  @override
  String get taskErrReference => 'Enter a reference answer';

  @override
  String get quizletHubTitle => 'Cards & Folders';

  @override
  String get quizletFilterAll => 'All';

  @override
  String get quizletFilterDecks => 'Decks';

  @override
  String get quizletFilterFolders => 'Folders';

  @override
  String get quizletDecksSection => 'Flashcard decks';

  @override
  String get quizletFoldersSection => 'Folders';

  @override
  String get quizletSearchHint => 'Search decks and folders…';

  @override
  String get quizletCreateDeckManual => 'Create deck';

  @override
  String get quizletCreateDeckImport => 'Smart import';

  @override
  String get quizletCreateFolderAction => 'New folder';

  @override
  String get quizletEmptyTitle => 'No decks or folders yet';

  @override
  String get quizletEmptySubtitle =>
      'Create a deck manually, import a word list, or organize a folder';

  @override
  String quizletDeleteDeckConfirm(String title) {
    return 'Delete deck “$title” and all its cards?';
  }

  @override
  String quizletDeleteFolderConfirm(String title) {
    return 'Delete folder “$title”?';
  }

  @override
  String get quizletFolderColorLabel => 'Folder color';

  @override
  String get quizletFolderIconLabel => 'Icon';

  @override
  String get quizletEditFolderTitle => 'Edit folder';

  @override
  String get moduleEditDeckAction => 'Edit deck';

  @override
  String get moduleDeleteDeckAction => 'Delete deck';

  @override
  String get moduleEditTermTitle => 'Edit card';

  @override
  String moduleDeleteTermConfirm(String term) {
    return 'Delete card “$term”?';
  }

  @override
  String get moduleSearchTermsHint => 'Search terms…';

  @override
  String get moduleFilterAllMastery => 'All statuses';

  @override
  String get moduleTermImageLabel => 'Card image (optional)';

  @override
  String get moduleModeFlashcardsSubtitle => 'Review terms';

  @override
  String get moduleModeLearnSubtitle => 'Adaptive mode';

  @override
  String get moduleModeMatchSubtitle => 'Match terms and meanings';

  @override
  String get moduleModeTestSubtitle => 'Test your knowledge';

  @override
  String get moduleOfflineCachedBadge => 'Offline cache';

  @override
  String get deckBuilderCreateTitle => 'New deck';

  @override
  String get deckBuilderEditTitle => 'Deck builder';

  @override
  String get deckBuilderFolderLabel => 'Folder (optional)';

  @override
  String get deckBuilderNoFolder => 'No folder';

  @override
  String deckBuilderCardsSection(int count) {
    return 'Cards ($count)';
  }

  @override
  String deckBuilderCardNumber(int number) {
    return 'Card $number';
  }

  @override
  String get deckBuilderAddCard => 'Add card';

  @override
  String get deckBuilderSwapSides => 'Swap sides';

  @override
  String get deckBuilderSaveCreate => 'Create deck';

  @override
  String get deckBuilderSaveUpdate => 'Save changes';

  @override
  String get deckBuilderErrTitleRequired => 'Enter a deck title';

  @override
  String get deckBuilderErrAtLeastOneCard =>
      'Fill in at least one card (term and definition)';

  @override
  String get deckBuilderSavedSuccess => 'Deck saved';

  @override
  String get smartImportPickFile => 'Pick .txt / .csv';

  @override
  String smartImportSelectedFile(String name) {
    return 'File: $name';
  }

  @override
  String get smartImportCleanupSwitch => 'Smart line cleanup';

  @override
  String get smartImportCleanupHint =>
      'Strips numbering, extra spaces, and auto-detects dashes/tabs';

  @override
  String get smartImportPresetsLabel => 'Quick delimiters';

  @override
  String get smartImportPresetTab => 'Tab';

  @override
  String smartImportCreateModuleButton(int count) {
    return 'Create deck ($count)';
  }

  @override
  String get smartImportDeckSettingsTitle => 'New deck settings';

  @override
  String get studySwipeHint => 'Swipe left to review · right if you know it';

  @override
  String get studyRepeatAction => 'Review';

  @override
  String get studySwitchToTyping => 'Type answer instead';

  @override
  String get studySwitchToOptions => 'Pick from choices';

  @override
  String get studySwapFrontBack => 'Swap card sides';

  @override
  String studyMatchPairsProgress(int matched, int total) {
    return 'Matched: $matched of $total';
  }

  @override
  String studyMatchTimerLabel(int seconds) {
    return '$seconds s';
  }

  @override
  String studyTestQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get studyTestTrueFalsePrompt => 'Is this match correct?';

  @override
  String get studyTestTrue => 'True';

  @override
  String get studyTestFalse => 'False';

  @override
  String get studyTestSubmitButton => 'Check test';

  @override
  String studyTestAnsweredProgress(int answered, int total) {
    return 'Answered: $answered of $total';
  }

  @override
  String get studyTestReviewMistakes => 'Test mistakes';

  @override
  String studyAccuracyLabel(int percent) {
    return 'Accuracy: $percent%';
  }

  @override
  String get studyRestartSession => 'Study again';

  @override
  String studyHardTermsTitle(int count) {
    return 'Hard terms ($count)';
  }

  @override
  String get studyOfflineQueuedNote => 'Saved offline, will sync when online';

  @override
  String folderTabModules(int count) {
    return 'Modules ($count)';
  }

  @override
  String folderTabTerms(int count) {
    return 'Terms ($count)';
  }

  @override
  String get folderCreateModuleButton => 'Create module';

  @override
  String get quizletCreateSheetTitle => 'Create';

  @override
  String get studyMatchMatchedFeedback => 'Match found!';

  @override
  String get studyMatchMismatchFeedback => 'Not a match, try again';

  @override
  String get studyStatLearnedLabel => 'Learned';

  @override
  String get studyStatMistakesLabel => 'Mistakes';

  @override
  String get deckBuilderVisibilityHint =>
      'Deck will be visible to other learners';

  @override
  String profileLevelFull(int level) {
    return 'Level $level';
  }

  @override
  String get profileStreakSubtitle => 'Streak';

  @override
  String get profileActivityCalendarTitle => 'Calendar';

  @override
  String get profileActivityCalendarSubtitle => 'Activity';

  @override
  String get profileDetailedStatsAction => 'Details';

  @override
  String get profileStatCourses => 'Courses';

  @override
  String get profileStatStudyTime => 'Study time';

  @override
  String get profileStatAvgScore => 'Avg score';

  @override
  String get profileLearningStatsTitle => 'Learning statistics';

  @override
  String get profileCompletedCoursesLabel => 'Completed courses';

  @override
  String get profileMasteredWordsLabel => 'Mastered words';

  @override
  String get profileLessonsCompletedLabel => 'Lessons completed';

  @override
  String get profileStudyTimeLabel => 'Study time';

  @override
  String profileDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String profileDurationMinutesOnly(int minutes) {
    return '${minutes}m';
  }

  @override
  String get profileCourseProgressTitle => 'Course progress';

  @override
  String get profileSeeAllAction => 'See all';

  @override
  String get profileShowLessAction => 'Show less';

  @override
  String get profileAchievementsTitle => 'Achievements';

  @override
  String get profileAllAchievementsAction => 'All achievements';

  @override
  String profileAchievementsProgress(int unlocked, int total) {
    return '$unlocked of $total';
  }

  @override
  String get profileUpdatedSuccess => 'Profile updated';

  @override
  String get profileAvatarSectionLabel => 'Profile photo';

  @override
  String get profileGuestBannerTitle => 'Guest account';

  @override
  String get profileGuestBannerSubtitle =>
      'Bind an email to keep your progress and achievements';

  @override
  String get profileGuestUpgradeAction => 'Bind email';

  @override
  String get profileQuickSettingsTitle => 'Quick settings';

  @override
  String get profileAllSettingsAction => 'All settings';

  @override
  String get achFirstCourseTitle => 'First course';

  @override
  String get achFirstCourseDesc => 'Complete your first course';

  @override
  String get achStreak7Title => '7-day streak';

  @override
  String get achStreak7Desc => 'Study 7 days in a row';

  @override
  String get achCourses5Title => '5 courses';

  @override
  String get achCourses5Desc => 'Finish 5 courses';

  @override
  String get achLessons50Title => '50 lessons';

  @override
  String get achLessons50Desc => 'Complete 50 micro-lessons';

  @override
  String get achWords1000Title => '1000 words';

  @override
  String get achWords1000Desc => 'Master 1000 flashcard terms';

  @override
  String get achMistakesFixerTitle => 'Mistakes fixer';

  @override
  String get achMistakesFixerDesc => 'Resolve 10 mistakes';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityTabCalendar => 'Calendar';

  @override
  String get activityTabStats => 'Statistics';

  @override
  String get activityCurrentStreakLabel => 'Current streak';

  @override
  String get activityPeriodWeek => 'Last 7 days';

  @override
  String get activityPeriodMonth => 'Last 30 days';

  @override
  String get activityPeriodYear => 'Last year';

  @override
  String get activityNoActivityOnDay => 'No study activity on this day';

  @override
  String activityDaySummary(
    String date,
    int lessons,
    int cards,
    int minutes,
    int xp,
  ) {
    return '$date · $lessons les. · $cards cards · ${minutes}m · +$xp XP';
  }

  @override
  String get activityChartTitle => 'Activity chart';

  @override
  String get activityMinutesUnit => 'm';

  @override
  String get activityWeekdayMon => 'Mo';

  @override
  String get activityWeekdayTue => 'Tu';

  @override
  String get activityWeekdayWed => 'We';

  @override
  String get activityWeekdayThu => 'Th';

  @override
  String get activityWeekdayFri => 'Fr';

  @override
  String get activityWeekdaySat => 'Sa';

  @override
  String get activityWeekdaySun => 'Su';

  @override
  String get activityMonthJan => 'January';

  @override
  String get activityMonthFeb => 'February';

  @override
  String get activityMonthMar => 'March';

  @override
  String get activityMonthApr => 'April';

  @override
  String get activityMonthMay => 'May';

  @override
  String get activityMonthJun => 'June';

  @override
  String get activityMonthJul => 'July';

  @override
  String get activityMonthAug => 'August';

  @override
  String get activityMonthSep => 'September';

  @override
  String get activityMonthOct => 'October';

  @override
  String get activityMonthNov => 'November';

  @override
  String get activityMonthDec => 'December';

  @override
  String get walletBuyCoinsTitle => 'Buy coins';

  @override
  String get walletBuyCoinsSubtitle =>
      'In-app currency for AI course generation, module unlocks, and more.';

  @override
  String get walletBuyAction => 'Buy';

  @override
  String get walletPopularBadge => 'Popular';

  @override
  String walletCoinsAmount(int coins) {
    return '$coins coins';
  }

  @override
  String get walletPackSubtitle100 => 'Starter pack';

  @override
  String get walletPackSubtitle300 => 'Great value';

  @override
  String get walletPackSubtitle600 => 'More possibilities';

  @override
  String get walletPackSubtitle1200 => 'For active learning';

  @override
  String get walletPackSubtitle2500 => 'Maximum value';

  @override
  String get settingsSyncSection => 'Sync & cache';

  @override
  String get settingsConnectionOnline => 'Online';

  @override
  String get settingsConnectionOffline => 'Offline';

  @override
  String settingsCachedSummary(int courses, int modules) {
    return 'Cached courses: $courses · Modules: $modules';
  }

  @override
  String settingsPendingSyncCount(int count) {
    return 'Pending sync: $count';
  }

  @override
  String get settingsAllSyncedLabel => 'All data synced';

  @override
  String get settingsSyncNowButton => 'Sync now';

  @override
  String get settingsClearCacheButton => 'Clear cache';

  @override
  String get settingsClearCacheTitle => 'Clear offline cache?';

  @override
  String get settingsClearCacheMessage =>
      'Downloaded courses and cached flashcard decks will be removed from this device. Pending progress will be kept.';

  @override
  String get settingsCacheClearedSuccess => 'Offline cache cleared';

  @override
  String get settingsSyncCompletedSuccess => 'Sync completed';

  @override
  String get settingsAboutTitle => 'About app';

  @override
  String get settingsAboutDescription =>
      'MicroStep is a microlearning app with 5-minute lessons, AI courses, and flashcard decks.';

  @override
  String settingsVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage =>
      'Your local session and offline cache on this device will be cleared.';

  @override
  String get logoutConfirmButton => 'Log out';

  @override
  String get settingsGuestUpgradeTitle => 'Save guest account';

  @override
  String get settingsGuestUpgradeSubtitle =>
      'Enter your email and credentials to upgrade into a permanent account.';

  @override
  String get settingsEmailBoundSuccess => 'Email bound successfully';

  @override
  String get authLoginHeading => 'Sign in';

  @override
  String get authLoginSubtitle => 'Continue learning and track your progress';

  @override
  String get authRegisterHeading => 'Create account';

  @override
  String get authRegisterSubtitle => 'Join and start learning today';

  @override
  String get authInvalidEmailFormat => 'Enter a valid email address';

  @override
  String get authPasswordResetHint =>
      'Enter your email to get a reset code, then set a new password.';

  @override
  String get authTermsNotice =>
      'By creating an account, you agree to MicroStep\'s Terms of Use.';

  @override
  String get studyOverrideCorrectAction => 'Override: I was right';

  @override
  String get navHome => 'Home';

  @override
  String get navCards => 'Cards';

  @override
  String get homeDailySummaryTitle => 'Daily summary';

  @override
  String get homeActivityChartHint => 'Tap for detailed stats';

  @override
  String get homeRecommendedCoursesTitle => 'Courses for you';

  @override
  String get homeAllCoursesAction => 'All courses';

  @override
  String get homeContinueEmptyTitle => 'Start a 5-minute lesson';

  @override
  String get homeContinueEmptySubtitle =>
      'Pick a course from the catalog or generate one with AI';

  @override
  String homeXpTotalLabel(int xp) {
    return '$xp XP';
  }

  @override
  String get coursesSegmentAll => 'All';

  @override
  String get coursesSegmentMine => 'Mine';

  @override
  String get coursesSegmentBookmarked => 'Saved';

  @override
  String get coursesCreateSheetTitle => 'Create course';

  @override
  String get onboardingModesBadge => '4 modes';

  @override
  String get settingsAddReminder => 'Add reminder';

  @override
  String get settingsReminderDuplicate =>
      'A reminder for this time already exists';

  @override
  String get homeCoursesEmptyTitle => 'No courses yet';

  @override
  String get homeCoursesEmptySubtitle => 'Your courses will appear here';

  @override
  String get authTagline => 'Learn in 5 minutes a day';

  @override
  String get authGuestHint =>
      'In guest mode you can browse the catalog, but cannot take courses';

  @override
  String get guestModeTitle => 'Guest Mode';

  @override
  String get guestBannerHomeTitle => 'Sign in to start learning';

  @override
  String get guestBannerHomeSubtitle =>
      'Save your progress, daily streak, and earn rewards';

  @override
  String get guestCourseBlockedNotice =>
      'Courses cannot be taken in guest mode';

  @override
  String get guestSignInToStart => 'Sign in to start';

  @override
  String get guestSignInToSaveProgress => 'Sign in to save your progress';

  @override
  String get guestProfileDescription =>
      'Sign in to save your progress, streak, XP, and ₸ coins';

  @override
  String get guestSettingsDescription =>
      'Sign in to take courses and sync your progress to the cloud';

  @override
  String get guestAvailableAfterLogin => 'Available after sign-in';

  @override
  String get guestAuthPromptTitle => 'Account sign-in required';

  @override
  String get guestAuthPromptBody =>
      'Sign in or register to take courses, save progress, and create content.';

  @override
  String get coursesCreateButtonShort => 'Create';

  @override
  String get foldersCreateButtonShort => 'Folder';

  @override
  String get foldersTabExplore => 'Explore';

  @override
  String foldersMistakesBanner(int count) {
    return 'Mistakes workout • $count terms';
  }

  @override
  String get moduleWordsImportAction => 'Words / Import';

  @override
  String get moduleStudyAction => 'Study module';

  @override
  String moduleAllWordsCount(int count) {
    return 'All words ($count)';
  }

  @override
  String moduleFavoritesCount(int count) {
    return '★ Favorites ($count)';
  }

  @override
  String get mistakesRepeatRemaining => 'Repeat remaining';

  @override
  String get settingsLearningSection => 'Learning';

  @override
  String get settingsThemeRowLabel => 'Theme';

  @override
  String get settingsThemeAutoShort => 'Auto';

  @override
  String get settingsLanguageRowLabel => 'Language';

  @override
  String profileXpToNextLevel(int xp, int level) {
    return '$xp XP to level $level';
  }

  @override
  String courseBuyAndStart(int coins) {
    return 'Unlock for $coins ₸';
  }

  @override
  String get battlesTitle => 'Battles';

  @override
  String get homeBattlesSubtitle => 'Live online quiz matches with players';

  @override
  String get battleJoinByCodeButton => 'Join by code';

  @override
  String get battleJoinByCodeTitle => 'Join room by code';

  @override
  String get battleJoinRoomAction => 'Join room';

  @override
  String get battleRoomCodeLabel => 'Room code';

  @override
  String get battleRoomCodeHint => '4 digits';

  @override
  String get battleRefreshTooltip => 'Refresh list';

  @override
  String get battleTabOpenRooms => 'Open rooms';

  @override
  String get battleTabPublic => 'Public';

  @override
  String get battleTabMine => 'Mine';

  @override
  String get battleCreateBattlefieldAction => 'New battlefield';

  @override
  String get battleOpenRoomsEmptyTitle => 'No open rooms right now';

  @override
  String get battleOpenRoomsEmptySubtitle =>
      'Refresh later or create your own room from a battlefield';

  @override
  String get battlePublicEmptyTitle => 'No public battlefields yet';

  @override
  String get battlePublicEmptySubtitle =>
      'Create the first battlefield and share it with other players';

  @override
  String get battleMineEmptyTitle => 'No battlefields yet';

  @override
  String get battleMineEmptySubtitle =>
      'Build a question set manually or with AI';

  @override
  String battleHostLabel(String host) {
    return 'Host: $host';
  }

  @override
  String battleAuthorLabel(String author) {
    return 'By $author';
  }

  @override
  String battleOpenRoomMeta(int current, int max, int seconds, String scoring) {
    return '$current / $max · ${seconds}s · $scoring';
  }

  @override
  String battleQuestionsCount(int count) {
    return '$count q.';
  }

  @override
  String battleSecondsShort(int seconds) {
    return '${seconds}s';
  }

  @override
  String get battleScoringSpeed => 'Speed';

  @override
  String get battleScoringFixed => 'Fixed';

  @override
  String get battleVisibilityPublic => 'Public';

  @override
  String get battleVisibilityCode => 'By code';

  @override
  String get battleDifficultyMixed => 'Mixed';

  @override
  String get battleDifficultyEasy => 'Easy';

  @override
  String get battleDifficultyMedium => 'Medium';

  @override
  String get battleDifficultyHard => 'Hard';

  @override
  String get battleOfflineTitle => 'Internet connection required';

  @override
  String get battleOfflineSubtitle =>
      'Online battles are played live with real players only.';

  @override
  String get battlefieldDetailTitle => 'Battlefield';

  @override
  String get battlePublicRoomToggle => 'Public room';

  @override
  String get battlePublicRoomHintOn => 'Room will be visible in Open rooms';

  @override
  String get battlePublicRoomHintOff => 'Join by 4-digit code only';

  @override
  String get battleCreateRoomButton => 'Create room';

  @override
  String battleDetailMetaLine(
    int questions,
    int answerSec,
    int pickSec,
    String scoring,
  ) {
    return '$questions q. · answer ${answerSec}s · pick ${pickSec}s · $scoring';
  }

  @override
  String battleDetailMaxQuestions(int maxQuestions) {
    return 'up to $maxQuestions rounds';
  }

  @override
  String get battleDeleteConfirmTitle => 'Delete battlefield?';

  @override
  String get battleDeleteConfirmMessage =>
      'This battlefield and its questions will be permanently removed.';

  @override
  String get battleDeletedSuccess => 'Battlefield deleted';

  @override
  String get battleMoreActionsTooltip => 'Actions';

  @override
  String get battleEditorCreateTitle => 'New battlefield';

  @override
  String get battleEditorEditTitle => 'Edit battlefield';

  @override
  String get battleEditorTitleLabel => 'Battlefield title';

  @override
  String get battleEditorTitleHint => 'e.g. SQL Fundamentals';

  @override
  String get battleEditorDescriptionLabel => 'Description (optional)';

  @override
  String get battleEditorSettingsTitle => 'Match settings';

  @override
  String get battleEditorAnswerTimeLabel => 'Answer time';

  @override
  String get battleEditorPickTimeLabel => 'Question pick time';

  @override
  String get battleEditorScoringLabel => 'Scoring mode';

  @override
  String get battleEditorVisibilityLabel => 'Battlefield visibility';

  @override
  String get battleEditorMaxQuestionsLabel =>
      'Max questions per match (optional)';

  @override
  String get battleEditorMaxQuestionsHint =>
      'Leave blank to play all questions (3..100)';

  @override
  String battleEditorQuestionsHeader(int count) {
    return 'Questions ($count)';
  }

  @override
  String battleEditorQuestionNumber(int number) {
    return 'Question $number';
  }

  @override
  String get battleEditorQuestionTextLabel => 'Question text';

  @override
  String get battleEditorPickerLabel => 'Card label (optional)';

  @override
  String get battleEditorPickerLabelHint =>
      'Short subtopic hint without spoiling';

  @override
  String battleEditorOptionLabel(int number) {
    return 'Option $number';
  }

  @override
  String get battleEditorMarkCorrectTooltip => 'Mark as correct answer';

  @override
  String get battleEditorRemoveOptionTooltip => 'Remove option';

  @override
  String get battleEditorRemoveQuestionTooltip => 'Remove question';

  @override
  String get battleEditorAddOption => 'Add option';

  @override
  String get battleEditorAddQuestion => 'Add question';

  @override
  String get battleEditorCreateSubmit => 'Create battlefield';

  @override
  String get battleEditorSaveSubmit => 'Save changes';

  @override
  String get battleEditorSavedSuccess => 'Battlefield saved';

  @override
  String battleCounterCharsWords(
    int chars,
    int maxChars,
    int words,
    int maxWords,
  ) {
    return '$chars/$maxChars chars · $words/$maxWords words';
  }

  @override
  String get battleAiGenerateButton => 'Generate with AI';

  @override
  String get battleAiSheetTitle => 'AI question generator';

  @override
  String battleAiBalanceLabel(int balance) {
    return 'Balance: $balance';
  }

  @override
  String get battleAiTopicLabel => 'Topic';

  @override
  String get battleAiTopicHint => 'At least 3 characters';

  @override
  String get battleAiDescLabel => 'Focus notes (optional)';

  @override
  String battleAiQuestionCountLabel(int count) {
    return 'Questions: $count';
  }

  @override
  String get battleAiOptionsCountLabel => 'Options per question';

  @override
  String get battleAiDifficultyLabel => 'Difficulty';

  @override
  String battleAiConfirmButton(int cost) {
    return 'Generate · $cost';
  }

  @override
  String get battleAiGeneratingLabel => 'Generating...';

  @override
  String battleAiQuestionsAdded(int count) {
    return 'Added $count questions';
  }

  @override
  String get battleConnectingLabel => 'Connecting to room...';

  @override
  String get battleTapToCopyCode => 'Tap to copy room code';

  @override
  String get battleCodeCopied => 'Room code copied';

  @override
  String battleTtlRemaining(int minutes) {
    return '$minutes min left';
  }

  @override
  String battleParticipantsHeader(int current, int max) {
    return 'Players ($current / $max)';
  }

  @override
  String get battleYouLabel => 'You';

  @override
  String get battleHostBadge => 'Host';

  @override
  String get battleStartMatchButton => 'Start match';

  @override
  String get battleNeedTwoPlayersHint =>
      'At least 2 players are needed to start';

  @override
  String get battleWaitingForHost => 'Waiting for host to start';

  @override
  String get battleGetReadyLabel => 'Get ready';

  @override
  String battleTotalRoundsLabel(int total) {
    return 'Rounds: $total';
  }

  @override
  String battleRoundProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String battleAnsweredProgress(int answered, int total) {
    return 'Answered $answered/$total';
  }

  @override
  String battleScoreCompact(int score) {
    return '$score pts';
  }

  @override
  String battleRoundPointsEarned(int points) {
    return 'Correct! +$points pts';
  }

  @override
  String get battleRoundWrongAnswer => 'Incorrect answer';

  @override
  String get battleRoundNoAnswer => 'Time is up';

  @override
  String get battlePickNextTitle => 'Pick the next question';

  @override
  String battleCardNumber(int number) {
    return 'Question #$number';
  }

  @override
  String battleOtherPlayerPicking(String name) {
    return '$name is picking the next question';
  }

  @override
  String get battleMatchFinishedTitle => 'Match results';

  @override
  String battleWinnerLabel(String names) {
    return 'Winner: $names';
  }

  @override
  String battleCorrectCount(int correct, int total) {
    return 'Correct: $correct/$total';
  }

  @override
  String get battleRematchButton => 'Rematch';

  @override
  String get battleExitButton => 'Leave';

  @override
  String get battleWaitingForRematchHint => 'The host can start a rematch';

  @override
  String get battleLeaveMatchTitle => 'Leave match?';

  @override
  String get battleLeaveMatchMessage =>
      'Leaving now will cancel the match for all players.';

  @override
  String get battleLeaveConfirmButton => 'Leave match';

  @override
  String battleMatchCancelledPlayerLeft(String name) {
    return 'Match cancelled: $name left the room';
  }

  @override
  String get battleMatchCancelledGeneric => 'Match was cancelled';

  @override
  String get battleConnectionLostMatch =>
      'Connection lost. The match was stopped.';

  @override
  String get battleErrInsufficientBalance => 'Not enough coins for generation';

  @override
  String get battleErrAiRateLimited =>
      'Please wait a few seconds before trying again';

  @override
  String get battleErrAiBusy => 'Generation is already running, please wait';

  @override
  String get battleErrAiGenerationFailed =>
      'Could not generate questions. Coins were refunded.';

  @override
  String get battleErrAiUnavailable => 'AI generation is currently unavailable';

  @override
  String get battleErrAiTopicTooShort => 'Topic must be at least 3 characters';

  @override
  String get battleErrAiTopicTooLong => 'Topic must not exceed 150 characters';

  @override
  String get battleErrRoomNotFound => 'Room with this code was not found';

  @override
  String get battleErrRoomExpired => 'This room has expired';

  @override
  String get battleErrMatchStarted =>
      'The match in this room has already started';

  @override
  String get battleErrRoomFull => 'This room is full';

  @override
  String get battleErrBattlefieldNotFound => 'Battlefield not found';

  @override
  String get battleErrForbidden => 'You do not have permission for this action';

  @override
  String get battleErrUnauthorized => 'Sign in to continue';

  @override
  String get battleErrAuthExpired =>
      'Your session expired or is invalid. Please sign in again.';

  @override
  String get battleErrNotEnoughQuestions =>
      'A battlefield requires at least 3 questions';

  @override
  String get battleErrNotEnoughPlayers =>
      'At least 2 players are required to start';

  @override
  String get battleErrNotHost => 'Only the host can perform this action';

  @override
  String get battleErrAlreadyAnswered =>
      'You have already answered this question';

  @override
  String get battleErrGeneric => 'Request failed. Please try again.';

  @override
  String get battleValTitleRequired => 'Enter a battlefield title';

  @override
  String get battleValMaxQuestionsRange =>
      'Max questions must be between 3 and 100';

  @override
  String battleValQuestionTextEmpty(int number) {
    return 'Question $number: enter question text';
  }

  @override
  String battleValQuestionTextLimit(int number) {
    return 'Question $number: exceeds limit (350 chars / 50 words)';
  }

  @override
  String battleValPickerLabelLimit(int number) {
    return 'Question $number: card label exceeds 25 chars or 3 words';
  }

  @override
  String battleValOptionEmpty(int number) {
    return 'Question $number: fill in all answer options';
  }

  @override
  String battleValOptionLimit(int number) {
    return 'Question $number: option exceeds 400 chars / 50 words';
  }

  @override
  String battleValOptionsDuplicate(int number) {
    return 'Question $number: answer options must be unique';
  }

  @override
  String get accountSettingsTitle => 'Account Details';

  @override
  String get accountPersonalInfoSection => 'Personal Info';

  @override
  String get accountSecuritySection => 'Security & Password';

  @override
  String get accountPasswordSectionSubtitle =>
      'Enter your current password and set a new one to keep your account secure';

  @override
  String get accountEmailOptionalLabel => 'Email (optional)';

  @override
  String get accountCurrentPasswordLabel => 'Current password';

  @override
  String get accountSaveProfileButton => 'Save changes';

  @override
  String get accountChangePasswordButton => 'Change password';

  @override
  String get accountPasswordChangedSuccess => 'Password changed successfully';

  @override
  String get accountPasswordSameAsCurrent =>
      'New password must be different from current password';

  @override
  String get accountUsernameTooShort => 'At least 3 characters';

  @override
  String get lessonEditorVideoTitle => 'Lesson video';

  @override
  String get lessonVideoUrlLabel => 'Video link (optional)';

  @override
  String get lessonVideoUrlHint => 'https://youtube.com/watch?v=...';

  @override
  String get lessonVideoInvalidUrl =>
      'Enter a valid link (http:// or https://)';

  @override
  String get lessonWatchVideoButton => 'Watch video';

  @override
  String get lessonVideoCopyLinkTooltip => 'Copy link';

  @override
  String get lessonVideoLinkCopied => 'Video link copied';

  @override
  String get lessonVideoOpenError => 'Could not open video link';

  @override
  String get lessonVideoBadge => 'Video';

  @override
  String get lessonContentOrVideoRequired => 'Add theory text or a video link';
}
