// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'MicroStep';

  @override
  String get navCourses => 'Курстар';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navFolders => 'Қалталар';

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get continueLearning => 'Жалғастыру';

  @override
  String get mistakesWorkoutTitle => 'Қателермен жұмыс';

  @override
  String get mistakesEmptyTitle => 'Қателер жоқ, тамаша жұмыс!';

  @override
  String get mistakesEmptySubtitle =>
      '5 минуттық сабақтар мен термин карточкаларын өтуді жалғастырыңыз.';

  @override
  String get topCoursesTitle => 'Үздік курстар';

  @override
  String get coursesEmptyTitle => 'Курстар әзірге табылмады';

  @override
  String get coursesEmptyCta => 'Курс жасау';

  @override
  String get foldersEmptyTitle => 'Әзірге қалталар жоқ';

  @override
  String get foldersEmptyCta => 'Қалта жасау';

  @override
  String get favoritesEmptyTitle => 'Таңдаулыда әзірге сөздер жоқ';

  @override
  String get reviewsEmptyTitle => 'Әзірге пікірлер жоқ. Алғашқы болыңыз!';

  @override
  String get saveLessonTermsToCards => 'Сабақ терминдерін карточкаларға сақтау';

  @override
  String get repeatHardTerms => 'Қиын сөздерді қайталау';

  @override
  String get studyAllTerms => 'Барлық сөздерді оқу';

  @override
  String get studyOnlyFavorites => 'Тек таңдаулылар';

  @override
  String get modeFlashcards => 'Карточкалар';

  @override
  String get modeLearn => 'Жаттау';

  @override
  String get modeMatch => 'Сәйкестендіру';

  @override
  String get modeTest => 'Тест';

  @override
  String get masteryNew => 'Жаңа';

  @override
  String get masteryLearning => 'Үйренуде';

  @override
  String get masteryMastered => 'Меңгерілді';

  @override
  String get aiStepPlanning => 'Жоспар құрылуда…';

  @override
  String get aiStepWritingLessons => '1–5 сабақтар жазылуда…';

  @override
  String get aiStepDone => 'Дайын';

  @override
  String get retryAction => 'Қайталау';

  @override
  String get errorNetwork =>
      'Интернет байланысы жоқ. Жүктелген курстар мен карточкалар қолжетімді.';

  @override
  String get errorServerColdStart =>
      'Сервер оянуда немесе уақытша қолжетімсіз. Қайталап көріңіз.';

  @override
  String get errorAiInvalidResponse =>
      'ЖИ жауабын өңдеу мүмкін болмады. Тақырыпты нақтылап көріңіз.';

  @override
  String get errorUnauthorized => 'Сессия аяқталды. Қайта кіріңіз.';

  @override
  String get authSubtitle =>
      '5 минуттық сабақтар, ЖИ-курстар және термин карточкалары';

  @override
  String get authLoginTab => 'Кіру';

  @override
  String get authRegisterTab => 'Тіркелу';

  @override
  String get authUsernameLabel => 'Логин';

  @override
  String get authPasswordLabel => 'Құпиясөз';

  @override
  String get authDisplayNameLabel => 'Аты (міндетті емес)';

  @override
  String get authEmailOptionalLabel =>
      'Қалпына келтіру поштасы (міндетті емес)';

  @override
  String get authLoginButton => 'Кіру';

  @override
  String get authRegisterButton => 'Аккаунт жасау';

  @override
  String get authForgotPassword => 'Құпиясөзді ұмыттыңыз ба?';

  @override
  String get authResetPasswordTitle => 'Құпиясөзді қалпына келтіру';

  @override
  String get authEmailLabel => 'Электрондық пошта';

  @override
  String get authSendResetToken => 'Код жіберу';

  @override
  String get authResetTokenLabel => 'Қалпына келтіру коды';

  @override
  String get authNewPasswordLabel => 'Жаңа құпиясөз';

  @override
  String get authResetPasswordButton => 'Құпиясөзді жаңарту';

  @override
  String get authFieldRequired => 'Осы өрісті толтырыңыз';

  @override
  String get authPasswordTooShort => 'Кемінде 6 таңба';

  @override
  String get commonSave => 'Сақтау';

  @override
  String get commonCancel => 'Бас тарту';

  @override
  String get commonDelete => 'Өшіру';

  @override
  String get commonEdit => 'Өңдеу';

  @override
  String get commonCreate => 'Жасау';

  @override
  String get commonDone => 'Дайын';

  @override
  String get commonNext => 'Келесі';

  @override
  String get commonFinish => 'Аяқтау';

  @override
  String get commonCheck => 'Тексеру';

  @override
  String get commonSearch => 'Іздеу…';

  @override
  String get commonPublic => 'Жалпыға ортақ';

  @override
  String get commonPrivate => 'Жеке';

  @override
  String get commonFree => 'Тегін';

  @override
  String get commonCoinsShort => 'тиын';

  @override
  String get commonMinutesShort => 'мин';

  @override
  String commonLessonsCount(int count) {
    return '$count саб.';
  }

  @override
  String commonTermsCount(int count) {
    return '$count сөз';
  }

  @override
  String commonModulesCount(int count) {
    return '$count мод.';
  }

  @override
  String commonLevelShort(int level) {
    return '$level-деңг.';
  }

  @override
  String commonXpAwarded(int xp) {
    return '+$xp XP';
  }

  @override
  String get coursesAllTitle => 'Барлық курстар';

  @override
  String get coursesSearchHint => 'Курстарды іздеу…';

  @override
  String get coursesSortNewest => 'Жаңалары';

  @override
  String get coursesSortTop => 'Рейтинг бойынша';

  @override
  String get coursesSortFree => 'Тегін';

  @override
  String get coursesFilterMine => 'Менікі';

  @override
  String get coursesCreateManual => 'Қолмен курс жасау';

  @override
  String get coursesCreateWithAi => 'ЖИ көмегімен курс жасау';

  @override
  String get coursesAiBadge => 'ЖИ';

  @override
  String get coursesOfflineBadge => 'Офлайн';

  @override
  String coursesPendingMistakes(int count) {
    return 'Қателер бар ($count): 2 минуттық жаттығу';
  }

  @override
  String get coursesOpenButton => 'Ашу';

  @override
  String get coursesEnrollButton => 'Курсқа жазылу';

  @override
  String get coursesEnrolledLabel => 'Сіз жазылдыңыз';

  @override
  String get coursesDownloadOffline => 'Офлайн жүктеу';

  @override
  String get coursesDownloadedOffline => 'Офлайн қолжетімді';

  @override
  String get coursesLessonsSection => 'Курс сабақтары';

  @override
  String get coursesNoLessonsYet => 'Бұл курста әзірге сабақтар жоқ';

  @override
  String get coursesReviewsSection => 'Пікірлер мен бағалар';

  @override
  String get coursesWriteReview => 'Пікір қалдыру';

  @override
  String get coursesEditReview => 'Пікірді өңдеу';

  @override
  String get coursesReviewHint => 'Курс туралы әсеріңізбен бөлісіңіз…';

  @override
  String get coursesSubmitReview => 'Пікір жіберу';

  @override
  String coursesAuthorPrefix(String name) {
    return 'Авторы: $name';
  }

  @override
  String coursesProgressLabel(int percent) {
    return 'Прогресс: $percent%';
  }

  @override
  String get difficultyBeginner => 'Бастапқы';

  @override
  String get difficultyIntermediate => 'Орташа';

  @override
  String get difficultyAdvanced => 'Күрделі';

  @override
  String get lessonTheoryTitle => 'Теория';

  @override
  String get lessonKeyTermsTitle => 'Сабақтың негізгі терминдері';

  @override
  String get lessonStartQuiz => 'Тексеруге өту';

  @override
  String get lessonCompleteWithoutQuiz => 'Сабақты аяқтау';

  @override
  String lessonQuestionProgress(int current, int total) {
    return '$total сұрақтың $current-і';
  }

  @override
  String get lessonTypeAnswerHint => 'Жауабыңызды жазыңыз…';

  @override
  String get lessonCorrectFeedback => 'Дұрыс!';

  @override
  String lessonWrongFeedback(String answer) {
    return 'Қате. Дұрыс жауап: $answer';
  }

  @override
  String get lessonCompletedTitle => 'Сабақ аяқталды!';

  @override
  String lessonScoreLabel(int score, int maxScore) {
    return 'Нәтиже: $score / $maxScore';
  }

  @override
  String lessonMistakesRecorded(int count) {
    return 'Жаттығуға қосылған қателер: $count';
  }

  @override
  String lessonTermsExportedSuccess(String title) {
    return 'Терминдер «$title» модуліне сақталды';
  }

  @override
  String get lessonModuleTitleHint => 'Жаңа карточка модулінің атауы';

  @override
  String get lessonBackToCourse => 'Курсқа оралу';

  @override
  String get courseEditorTitle => 'Курс жасау';

  @override
  String get courseTitleLabel => 'Курс атауы';

  @override
  String get courseDescriptionLabel => 'Сипаттама';

  @override
  String get courseCoverUrlLabel => 'Мұқаба сілтемесі (міндетті емес)';

  @override
  String get courseCategoryLabel => 'Санат';

  @override
  String get courseTagsLabel => 'Тегтер (үтір арқылы)';

  @override
  String get courseDifficultyLabel => 'Күрделілік';

  @override
  String get coursePriceCoinsLabel => 'Бағасы (тиын, 0 = тегін)';

  @override
  String get coursePublicSwitch => 'Барлығына жариялау';

  @override
  String get courseAddLessonButton => 'Сабақ қосу';

  @override
  String get coursePublishButton => 'Курсты сақтау';

  @override
  String get lessonEditorTitle => 'Сабақ';

  @override
  String get lessonTitleLabel => 'Сабақ атауы';

  @override
  String get lessonMinutesLabel => 'Ұзақтығы (мин)';

  @override
  String get lessonTheoryLabel => 'Теория мәтіні (Markdown)';

  @override
  String get lessonQuizzesSection => 'Тексеру тапсырмалары';

  @override
  String get lessonAddQuizButton => 'Тапсырма қосу';

  @override
  String get lessonQuizPromptLabel => 'Сұрақ мәтіні';

  @override
  String get lessonQuizTypeLabel => 'Тапсырма түрі';

  @override
  String get lessonQuizTypeSingle => 'Бір жауап';

  @override
  String get lessonQuizTypeMultiple => 'Бірнеше жауап';

  @override
  String get lessonQuizTypeTrueFalse => 'Дұрыс / Бұрыс';

  @override
  String get lessonQuizTypeText => 'Мәтіндік жауап';

  @override
  String get lessonQuizOptionsLabel => 'Нұсқалар (әр жолда біреуден)';

  @override
  String get lessonQuizCorrectIndexLabel => 'Дұрыс нұсқа нөмірі (1-ден)';

  @override
  String get lessonQuizCorrectTextLabel => 'Дұрыс жауап';

  @override
  String get lessonQuizExplanationLabel => 'Түсіндірме (міндетті емес)';

  @override
  String get lessonAddTermButton => 'Термин қосу';

  @override
  String get lessonTermLabel => 'Термин';

  @override
  String get lessonDefinitionLabel => 'Анықтама';

  @override
  String get aiCourseTitle => 'ЖИ-мен курс жасау';

  @override
  String get aiTopicLabel => 'Курс тақырыбы';

  @override
  String get aiTopicHint => 'Мысалы: Python негіздері';

  @override
  String get aiLanguageLabel => 'Курс тілі';

  @override
  String get aiLessonsCountLabel => 'Сабақтар саны';

  @override
  String get aiExtraPromptLabel => 'Қосымша тілектер (міндетті емес)';

  @override
  String get aiNotesLabel => 'Конспект / жазбалар (міндетті емес)';

  @override
  String aiCostNotice(int coins) {
    return 'Жасау құны: $coins тиын';
  }

  @override
  String get aiGenerateButton => 'Курс жасау';

  @override
  String get aiPreviewTitle => 'Курсты алдын ала қарау';

  @override
  String get aiPreviewHint =>
      'Сақтау алдында атауын, сипаттамасын және сабақтарын өңдей аласыз.';

  @override
  String get aiSaveCourseButton => 'Курсты сақтау';

  @override
  String get foldersTabMy => 'Менің қалталарым';

  @override
  String get foldersTabPublic => 'Жалпыға ортақ';

  @override
  String get foldersSearchHint => 'Қалталарды іздеу…';

  @override
  String get foldersCreateFolder => 'Жаңа қалта';

  @override
  String get foldersCreateModule => 'Жаңа модуль';

  @override
  String get foldersTitleLabel => 'Қалта атауы';

  @override
  String get foldersDescriptionLabel => 'Сипаттама';

  @override
  String get foldersSaveAction => 'Өзіме сақтау';

  @override
  String get foldersSavedLabel => 'Сақталды';

  @override
  String get foldersModulesSection => 'Қалтадағы модульдер';

  @override
  String get foldersNoModulesYet => 'Қалтада әзірге модульдер жоқ';

  @override
  String get moduleTitleLabel => 'Модуль атауы';

  @override
  String get moduleDescriptionLabel => 'Модуль сипаттамасы';

  @override
  String get moduleDisplaySettings => 'Көрсету баптаулары';

  @override
  String get moduleShowTermFirst => 'Алдымен термин';

  @override
  String get moduleShowDefFirst => 'Алдымен аударма';

  @override
  String get moduleShuffleTerms => 'Кездейсоқ рет';

  @override
  String get moduleAddTerm => 'Сөз қосу';

  @override
  String get moduleSmartImport => 'Ақылды импорт';

  @override
  String get moduleTermsSection => 'Сөздер тізімі';

  @override
  String get moduleNoTermsYet => 'Модульде әзірге сөздер жоқ';

  @override
  String get moduleTapToFlip => 'Аудару үшін карточканы басыңыз';

  @override
  String get moduleFrontSide => 'Термин';

  @override
  String get moduleBackSide => 'Анықтама';

  @override
  String get moduleStillLearning => 'Әлі оқып жатырмын';

  @override
  String get moduleKnowIt => 'Білемін';

  @override
  String get moduleMatchInstruction =>
      'Терминдер мен анықтамаларды сәйкестендіріңіз';

  @override
  String get moduleSessionFinished => 'Жаттығу аяқталды!';

  @override
  String moduleLearnedCount(int count) {
    return 'Меңгерілді: $count';
  }

  @override
  String moduleMistakesCount(int count) {
    return 'Қателер: $count';
  }

  @override
  String get moduleBackToModule => 'Модульге оралу';

  @override
  String get smartImportTitle => 'Сөздерді ақылды импорттау';

  @override
  String get smartImportPasteLabel => 'Сөздер мәтінін қойыңыз';

  @override
  String get smartImportPasteHint =>
      'Мысалы:\napple[niko]алма\nbook[niko]кітап';

  @override
  String get smartImportTermDelimiter => 'Сөз бен аударма бөлгіші';

  @override
  String get smartImportCardDelimiter => 'Карточка бөлгіші (әдепкіде Enter)';

  @override
  String get smartImportReplaceSwitch => 'Бар сөздерді ауыстыру';

  @override
  String smartImportPreviewCount(int count) {
    return 'Табылған жұптар: $count';
  }

  @override
  String smartImportSkippedCount(int count) {
    return 'Өткізілген жолдар: $count';
  }

  @override
  String smartImportCommitButton(int count) {
    return 'Импорттау ($count)';
  }

  @override
  String get mistakesSourceLesson => 'Сабақтан';

  @override
  String get mistakesSourceFlashcard => 'Карточкадан';

  @override
  String mistakesEstimatedTime(int minutes, int count) {
    return '~$minutes мин · Қалды: $count';
  }

  @override
  String get mistakesCompletedTitle => 'Қателер түзетілді!';

  @override
  String mistakesResolvedCount(int count) {
    return 'Түзетілді: $count';
  }

  @override
  String mistakesRemainingCount(int count) {
    return 'Шешілмегені қалды: $count';
  }

  @override
  String get profileEditTitle => 'Профильді өңдеу';

  @override
  String get profileDisplayNameLabel => 'Көрсетілетін аты';

  @override
  String get profileBioLabel => 'Өзім туралы';

  @override
  String get profileAvatarUrlLabel => 'Аватар сілтемесі';

  @override
  String get profileStreakTitle => 'Серия';

  @override
  String profileStreakDays(int days) {
    return '$days күн';
  }

  @override
  String profileLongestStreak(int days) {
    return 'Рекорд: $days күн';
  }

  @override
  String get profileBalanceTitle => 'Баланс';

  @override
  String get profileGetCoinsButton => 'Тиын алу';

  @override
  String get profileHeatmapTitle => 'Белсенділік';

  @override
  String get profileHeatmapLess => 'Аз';

  @override
  String get profileHeatmapMore => 'Көп';

  @override
  String profileHeatmapDayDetails(String date, int lessons, int cards, int xp) {
    return '$date: $lessons сабақ, $cards карточка, +$xp XP';
  }

  @override
  String get profileStatsTitle => 'Статистика';

  @override
  String get profileStatStudyDays => 'Оқу күндері';

  @override
  String get profileStatLessons => 'Сабақтар';

  @override
  String get profileStatCards => 'Карточкалар';

  @override
  String get profileStatMistakesFixed => 'Түзетілген қате';

  @override
  String get profileStatMinutes => 'Минут';

  @override
  String get profileCreatedCoursesTitle => 'Жасалған курстар';

  @override
  String get profileEnrolledCoursesTitle => 'Оқып жатқан курстар';

  @override
  String get profileNoCoursesYet => 'Әзірге бос';

  @override
  String get walletTitle => 'Балансты толтыру';

  @override
  String get walletCurrentBalance => 'Ағымдағы баланс';

  @override
  String get walletSimulatedNote =>
      'Нақты ақша шешілмейтін сынақтық сатып алу (MVP).';

  @override
  String get walletPackSmall => 'Бастапқы (+100)';

  @override
  String get walletPackMedium => 'Оңтайлы (+300)';

  @override
  String get walletPackLarge => 'Максимум (+1000)';

  @override
  String get walletTransactionsTitle => 'Операциялар тарихы';

  @override
  String get walletNoTransactions => 'Әзірге операциялар жоқ';

  @override
  String walletPurchasedSuccess(int coins) {
    return '+$coins тиын есептелді';
  }

  @override
  String get settingsAppearanceSection => 'Безендіру';

  @override
  String get settingsThemeSystem => 'Жүйелік';

  @override
  String get settingsThemeLight => 'Жарық';

  @override
  String get settingsThemeDark => 'Қараңғы';

  @override
  String get settingsLanguageSection => 'Интерфейс тілі';

  @override
  String get settingsRemindersSection => 'Оқу туралы еске салғыштар';

  @override
  String get settingsRemindersToggle => 'Күнделікті еске салу';

  @override
  String get settingsReminderTimeLabel => 'Еске салу уақыты';

  @override
  String get settingsAccountSection => 'Аккаунт';

  @override
  String get settingsBindEmailButton => 'Поштаны байланыстыру';

  @override
  String settingsEmailBound(String email) {
    return 'Пошта: $email';
  }

  @override
  String get settingsLogoutButton => 'Аккаунттан шығу';

  @override
  String get settingsOfflineSection => 'Офлайн қолжетімділік';

  @override
  String get settingsOfflineDownloadToggle => 'Курстарды жүктеу (офлайн)';

  @override
  String get onboardingSkip => 'Өткізіп жіберу';

  @override
  String get onboardingStartButton => 'Бастау';

  @override
  String get onboardingSlide1Title => 'Оқуды әдетке айналдыр';

  @override
  String get onboardingSlide1Subtitle =>
      'Ұзақ дәрістерсіз және артық жүктемесіз қысқа 5 минуттық сабақтар.';

  @override
  String get onboardingSlide2Title => 'Карточкалар мен ақылды терминдер';

  @override
  String get onboardingSlide2Subtitle =>
      'Сабақтағы терминдерді карточкаларға сақтап, 4 режимде жаттаңыз және қателермен 2 минутта жұмыс істеңіз.';

  @override
  String get onboardingSlide3Title => 'ЖИ-көмекші және күндер сериясы';

  @override
  String get onboardingSlide3Subtitle =>
      'ЖИ көмегімен кез келген тақырыпта курс жасап, прогресті жылу картасынан бақылаңыз.';

  @override
  String get authLoginOrEmailLabel => 'Логин немесе пошта';

  @override
  String get authConfirmPasswordLabel => 'Құпиясөзді қайталаңыз';

  @override
  String get authPasswordsDoNotMatch => 'Құпиясөздер сәйкес келмейді';

  @override
  String get authUsernameInvalidFormat =>
      'Тек латын әріптері, сандар, нүкте, дефис немесе _';

  @override
  String get authOrDivider => 'немесе';

  @override
  String get authContinueAsGuest => 'Қонақ ретінде кіру';

  @override
  String get authNoAccountPrompt => 'Аккаунтыңыз жоқ па?';

  @override
  String get authHaveAccountPrompt => 'Аккаунтыңыз бар ма?';

  @override
  String get authSwitchToRegister => 'Тіркелу';

  @override
  String get authSwitchToLogin => 'Кіру';

  @override
  String get authGuestBadge => 'Қонақ режимі';

  @override
  String get mediaPickGalleryOrFile => 'Құрылғыдан фото таңдау';

  @override
  String get mediaPickCamera => 'Фотоға түсіру';

  @override
  String get mediaEnterUrlAction => 'Сілтемені (URL) енгізу';

  @override
  String get mediaUploading => 'Сурет жүктелуде…';

  @override
  String get mediaUploadSuccess => 'Сурет жүктелді';

  @override
  String get mediaRemoveImage => 'Суретті өшіру';

  @override
  String get walletConditionalDisclaimer =>
      'Бағалар шартты. Бұл ішкі валюта, нақты ақша шешілмейді.';

  @override
  String homeGreeting(String name) {
    return 'Сәлем, $name!';
  }

  @override
  String get homeGreetingSubtitle => 'Күніне 5 минут, тақырып меңгеріледі';

  @override
  String get homeNotificationsTooltip => 'Оқу еске салғыштары';

  @override
  String get homeRemindersDisabledNote => 'Күнделікті еске салғыштар өшірулі';

  @override
  String get homeOpenSettingsAction => 'Баптауларды ашу';

  @override
  String get continueLearningFull => 'Оқуды жалғастыру';

  @override
  String get quickActionContinue => 'Жалғастыру';

  @override
  String get quickActionCreateAi => 'ЖИ-мен жасау';

  @override
  String get quickActionCreateCourse => 'Курс жасау';

  @override
  String get quickActionImportWords => 'Сөз импорттау';

  @override
  String get quickActionNoContinueCourse =>
      'Бастау үшін каталогтан кез келген курсты ашыңыз';

  @override
  String get quickImportDialogTitle => 'Сөздерді жылдам импорттау';

  @override
  String get quickImportStartAction => 'Импорттау';

  @override
  String get quickImportOpenFolders => 'Қалталарды ашу';

  @override
  String get categoryAll => 'Барлығы';

  @override
  String get categoryProgramming => 'Бағдарламалау';

  @override
  String get categoryLanguages => 'Тілдер';

  @override
  String get categoryDesign => 'Дизайн';

  @override
  String get categoryBusiness => 'Бизнес';

  @override
  String get categoryScience => 'Ғылым';

  @override
  String get coursesFilterBookmarked => 'Бетбелгілер';

  @override
  String get coursesResetFilters => 'Сүзгілерді тазарту';

  @override
  String get coursesLoadMore => 'Тағы жүктеу';

  @override
  String get coursesBookmarkAdd => 'Бетбелгіге қосу';

  @override
  String get coursesBookmarkRemove => 'Бетбелгіден алу';

  @override
  String get coursesBookmarkedSuccess => 'Курс бетбелгіге қосылды';

  @override
  String get coursesUnbookmarkedSuccess => 'Курс бетбелгіден алынды';

  @override
  String get walletTopUpBannerTitle => 'Балансты толтыру';

  @override
  String get walletTopUpButton => 'Толтыру';

  @override
  String get courseShareAction => 'Бөлісу';

  @override
  String get courseShareSheetTitle => 'Курспен бөлісу';

  @override
  String get courseShareCopyButton => 'Сипаттаманы көшіру';

  @override
  String get courseShareCopied => 'Курс сипаттамасы көшірілді';

  @override
  String get courseProgressTitle => 'Курс прогресі';

  @override
  String courseProgressLessonsRatio(int completed, int total) {
    return '$total сабақтың $completed-і';
  }

  @override
  String get courseTabAbout => 'Курс туралы';

  @override
  String get courseTabLessons => 'Сабақтар';

  @override
  String get courseTabReviews => 'Пікірлер';

  @override
  String get courseStartButton => 'Курсты бастау';

  @override
  String get courseContinueButton => 'Курсты жалғастыру';

  @override
  String get courseAboutDescriptionTitle => 'Курс сипаттамасы';

  @override
  String get courseAboutNoDescription =>
      'Автор әзірге толық сипаттама қоспаған.';

  @override
  String get courseAboutTagsTitle => 'Тегтер';

  @override
  String get courseAboutDetailsTitle => 'Бағдарлама туралы';

  @override
  String courseEnrolledStudents(int count) {
    return '$count оқушы';
  }

  @override
  String get courseOtherLessonsModule => 'Қосымша сабақтар';

  @override
  String get lessonTypeTheory => 'Теория';

  @override
  String get lessonTypePractice => 'Тәжірибе';

  @override
  String get lessonTypeQuiz => 'Квиз';

  @override
  String get courseEnrolledSuccess => 'Курсқа сәтті жазылдыңыз!';

  @override
  String get courseOfflineSavedSuccess => 'Курс офлайн режимге сақталды';

  @override
  String get courseOfflineRemovedSuccess => 'Курс офлайн жадыдан өшірілді';

  @override
  String get courseReviewSubmittedSuccess => 'Пікір жарияланды!';

  @override
  String get courseReviewDeletedSuccess => 'Пікіріңіз өшірілді';

  @override
  String lessonStepProgress(int current, int total) {
    return '$total сабақтың $current-і';
  }

  @override
  String get lessonEmptyContentTitle => 'Бұл сабақта әзірге материалдар жоқ';

  @override
  String get lessonExamplesTitle => 'Мысалдар';

  @override
  String get lessonExampleDefaultTitle => 'Мысал';

  @override
  String get lessonCopyCodeTooltip => 'Кодты көшіру';

  @override
  String get lessonCodeCopied => 'Код көшірілді';

  @override
  String get lessonMatchingTitle => 'Жұптарды сәйкестендіру';

  @override
  String get lessonMatchingInstruction =>
      'Әр терминді оның анықтамасымен сәйкестендіріңіз';

  @override
  String get lessonMatchingWrongFeedback => 'Кейбір жұптар қате қосылған';

  @override
  String get lessonQuizTypeMatching => 'Жұптарды сәйкестендіру';

  @override
  String get lessonQuizTypeSelfCheck => 'Еркін жауап (өзін-өзі тексеру)';

  @override
  String get lessonSelfCheckHint => 'Жауапты өз сөзіңізбен жазыңыз…';

  @override
  String get lessonShowReferenceAnswer => 'Үлгі жауапты көрсету';

  @override
  String get lessonReferenceAnswerLabel => 'Үлгі жауап';

  @override
  String get lessonYourAnswerLabel => 'Сіздің жауабыңыз';

  @override
  String get lessonSelfCheckPrompt => 'Жауабыңызды үлгімен салыстырыңыз:';

  @override
  String get lessonSelfCheckCorrectBtn => 'Дұрыс жауап бердім';

  @override
  String get lessonSelfCheckWrongBtn => 'Қате болды';

  @override
  String get courseCompletedTitle => 'Курс аяқталды!';

  @override
  String courseCompletedSubtitle(String title) {
    return 'Керемет жұмыс! Сіз «$title» курсын аяқтадыңыз';
  }

  @override
  String get lessonAccuracyLabel => 'Дәлдік';

  @override
  String lessonCorrectAnswersCount(int score, int maxScore) {
    return '$maxScore ішінен $score';
  }

  @override
  String get lessonCorrectAnswersSubtitle => 'Дұрыс жауап';

  @override
  String get lessonTheoryCompletedLabel => 'Теория оқылды';

  @override
  String get lessonTimeSpentSubtitle => 'Өту уақыты';

  @override
  String get lessonYourRewardTitle => 'Сіздің марапатыңыз';

  @override
  String lessonCoinsTengeEarned(int coins) {
    return '+$coins ₸';
  }

  @override
  String lessonStreakBonusLabel(int coins) {
    return 'Серия бонусы +$coins ₸';
  }

  @override
  String get lessonRepeatNoCoinsNote => 'Сабақты қайталау';

  @override
  String get lessonLevelUpBadge => 'Жаңа деңгей!';

  @override
  String lessonUnlockedBadgeLabel(String title) {
    return '«$title» белгісі';
  }

  @override
  String get lessonStatsSectionTitle => 'Статистика';

  @override
  String get lessonCurrentStreakLabel => 'Ағымдағы серия';

  @override
  String get lessonCourseProgressLabel => 'Курс прогресі';

  @override
  String get lessonNextLessonButton => 'Келесі сабақ';

  @override
  String get lessonToCourseButton => 'Курсқа оралу';

  @override
  String lessonPracticeMistakesButton(int count) {
    return 'Қатемен жұмыс ($count)';
  }

  @override
  String mistakesPreviousAnswerLabel(String answer) {
    return 'Алдыңғы жауабыңыз: $answer';
  }

  @override
  String mistakesRepeatCountBadge(int count) {
    return '×$count';
  }

  @override
  String get categoryGeneral => 'Жалпы';

  @override
  String get aiGenHeroSubtitle =>
      'Тақырыпты сипаттаңыз: ЖИ теория, мысалдар және тапсырмалары бар микро-курс құрастырады';

  @override
  String get aiGenGoalsLabel => 'Оқу мақсаттары';

  @override
  String get aiGenGoalsMultiHint => 'Бірнешеуін таңдауға болады';

  @override
  String get aiGoalUnderstandTopic => 'Тақырыпты түсіну';

  @override
  String get aiGoalPractice => 'Көбірек тәжірибе';

  @override
  String get aiGoalExamPrep => 'Емтиханға дайындық';

  @override
  String get aiGoalVocabulary => 'Терминдер мен сөздік';

  @override
  String get aiGenDurationLabel => 'Ұзақтығы';

  @override
  String get aiGenFormatLabel => 'Формат';

  @override
  String aiGenFormatValue(int count) {
    return '$count мини-сабақ + тесттер';
  }

  @override
  String get aiGenExtraSection => 'Қосымша баптаулар және файл';

  @override
  String get aiGenAttachFile => 'Конспект тіркеу (.txt, .md, .csv)';

  @override
  String get aiGenCostLabel => 'Генерация құны';

  @override
  String get aiGenBalanceLabel => 'Сіздің балансыңыз';

  @override
  String aiGenInsufficientCoins(int cost, int balance) {
    return 'Монета жеткіліксіз: ₸$cost қажет, баланста ₸$balance';
  }

  @override
  String get aiGenTopUpAction => 'Толықтыру';

  @override
  String get aiGenPrivateNote =>
      'Курс жеке ретінде сақталады, кейінірек жариялай аласыз';

  @override
  String get aiGenStepAnalyze => 'Тақырыпты талдау';

  @override
  String get aiGenStepStructure => 'Курс құрылымын таңдау';

  @override
  String get aiGenStepMaterials => 'Материалдар мен мысалдар жасау';

  @override
  String get aiGenStepQuiz => 'Тапсырмалар мен мини-тест дайындау';

  @override
  String get aiGenGeneratingTitle => 'Курсыңыз жасалуда…';

  @override
  String get aiGenGeneratingSubtitle => 'Әдетте бұл 15–40 секунд алады';

  @override
  String get aiGenErrorTitle => 'Курсты жасау мүмкін болмады';

  @override
  String get aiGenSaveErrorHint =>
      'Курс генерацияланды, бірақ серверге сақталмады. Қайта сақтап көріңіз.';

  @override
  String get builderTitle => 'Курс конструкторы';

  @override
  String get builderDefaultModuleTitle => 'Негізгі модуль';

  @override
  String get builderUntitledCourse => 'Атаусыз жаңа курс';

  @override
  String get builderTabStructure => 'Құрылым';

  @override
  String get builderTabSettings => 'Баптаулар';

  @override
  String get builderTabPreview => 'Алдын ала қарау';

  @override
  String get builderSaveDraft => 'Жоба';

  @override
  String get builderPublish => 'Жариялау';

  @override
  String get builderSaveChanges => 'Сақтау';

  @override
  String get builderDraftSaved => 'Курс жобасы сақталды';

  @override
  String get builderChangesSaved => 'Курс өзгерістері сақталды';

  @override
  String get builderPublished => 'Курс жарияланды!';

  @override
  String get builderErrTitleTooShort =>
      'Курс атауын енгізіңіз (кемінде 2 таңба)';

  @override
  String get builderErrNoLessons =>
      'Жарияламас бұрын кемінде бір сабақ қосыңыз';

  @override
  String get builderErrSave => 'Курсты сақтау мүмкін болмады';

  @override
  String get builderModuleNameLabel => 'Модуль атауы';

  @override
  String get builderAddModule => 'Модуль қосу';

  @override
  String builderNewModuleDefault(int number) {
    return '$number-модуль';
  }

  @override
  String get builderModuleRename => 'Модуль атауын өзгерту';

  @override
  String get builderMoveUp => 'Жоғары жылжыту';

  @override
  String get builderMoveDown => 'Төмен жылжыту';

  @override
  String builderDeleteModuleConfirm(String title) {
    return '«$title» модулін барлық сабақтарымен бірге өшіру керек пе?';
  }

  @override
  String builderDeleteLessonConfirm(String title) {
    return '«$title» сабағын өшіру керек пе?';
  }

  @override
  String get builderLessonMoveTo => 'Басқа модульге ауыстыру';

  @override
  String get builderDiscardTitle => 'Сақтамай шығу керек пе?';

  @override
  String get builderDiscardMessage =>
      'Курстағы сақталмаған өзгерістер жоғалады.';

  @override
  String get builderDiscardConfirm => 'Шығу';

  @override
  String get builderKeepEditing => 'Қалу';

  @override
  String get builderEmptyTitle => 'Әзірге модульдер жоқ';

  @override
  String get builderEmptySubtitle =>
      'Алғашқы модульді жасап, ішіне микро-сабақтар қосыңыз';

  @override
  String get builderModulesTitle => 'Курс бағдарламасы';

  @override
  String get builderModuleNoLessons => 'Бұл модульде әзірге сабақтар жоқ';

  @override
  String get builderCoverLabel => 'Курс мұқабасы';

  @override
  String get builderPublicHint =>
      'Курс каталогта басқа пайдаланушыларға көрінеді';

  @override
  String get builderStatusDraft => 'Жоба';

  @override
  String get builderStatusPublished => 'Жарияланған';

  @override
  String get lessonBlockExample => 'Код мысалы / талдау';

  @override
  String get lessonBlockKeyTerm => 'Негізгі термин';

  @override
  String get lessonExampleTitleLabel => 'Мысал атауы';

  @override
  String get lessonExampleLanguageLabel => 'Тіл (мысалы, python, dart)';

  @override
  String get lessonExampleCodeLabel => 'Код немесе үзінді';

  @override
  String get lessonExampleExplanationLabel => 'Түсіндірме';

  @override
  String lessonBlockOptionsCount(int count) {
    return '$count нұсқа';
  }

  @override
  String lessonBlockPairsCount(int count) {
    return '$count жұп';
  }

  @override
  String get lessonEditorTypeLabel => 'Сабақ түрі';

  @override
  String get lessonEditorContentTitle => 'Теория (Markdown)';

  @override
  String get lessonToolbarCode => 'Код блогы';

  @override
  String get lessonToolbarList => 'Тізім';

  @override
  String get lessonEditorTheoryHint =>
      'Сабақ тақырыбын қысқаша түсіндіріңіз (3–5 минуттық оқу)…';

  @override
  String get lessonEditorImagesTitle => 'Суреттер';

  @override
  String get lessonEditorBlocksTitle => 'Тапсырмалар, мысалдар және терминдер';

  @override
  String get lessonEditorNoBlocks =>
      'Тест, сәйкестендіру, еркін жауап, мысал немесе термин қосыңыз';

  @override
  String get lessonEditorAddBlock => 'Блок қосу';

  @override
  String get lessonEditorSaveLesson => 'Сабақты сақтау';

  @override
  String get taskEditorTitle => 'Тапсырма редакторы';

  @override
  String get taskTypeQuiz => 'Квиз';

  @override
  String get taskTypeMatching => 'Сәйкестендіру';

  @override
  String get taskTypeFreeAnswer => 'Еркін жауап';

  @override
  String get taskQuestionLabel => 'Сұрақ мәтіні';

  @override
  String get taskInstructionLabel => 'Тапсырма нұсқаулығы';

  @override
  String get taskMultipleCorrectSwitch => 'Бірнеше дұрыс жауап';

  @override
  String get taskMarkCorrectTooltip => 'Дұрыс деп белгілеу';

  @override
  String taskOptionLabel(int number) {
    return '$number-нұсқа';
  }

  @override
  String get taskAddOption => 'Нұсқа қосу';

  @override
  String get taskPairLeftLabel => 'Сол жақта (термин)';

  @override
  String get taskPairRightLabel => 'Оң жақта (жұп)';

  @override
  String get taskAddPair => 'Жұп қосу';

  @override
  String get taskReferenceLabel => 'Үлгі жауап';

  @override
  String get taskAutoCheckSwitch => 'Дәл сәйкестікті автотексеру';

  @override
  String get taskAutoCheckHint =>
      'Онсыз оқушы жауапты өзі тексереді (өзін-өзі тексеру)';

  @override
  String get taskErrQuestion => 'Сұрақ мәтінін енгізіңіз (кемінде 2 таңба)';

  @override
  String get taskErrOptions => 'Кемінде 2 жауап нұсқасын толтырыңыз';

  @override
  String get taskErrCorrect => 'Кемінде бір дұрыс нұсқаны белгілеңіз';

  @override
  String get taskErrPairs => 'Сәйкестендіру үшін кемінде 2 жұпты толтырыңыз';

  @override
  String get taskErrReference => 'Үлгі жауапты енгізіңіз';

  @override
  String get quizletHubTitle => 'Карточкалар және қалталар';

  @override
  String get quizletFilterAll => 'Барлығы';

  @override
  String get quizletFilterDecks => 'Колодалар';

  @override
  String get quizletFilterFolders => 'Қалталар';

  @override
  String get quizletDecksSection => 'Карточка колодалары';

  @override
  String get quizletFoldersSection => 'Қалталар';

  @override
  String get quizletSearchHint => 'Колодалар мен қалталарды іздеу…';

  @override
  String get quizletCreateDeckManual => 'Колода құру';

  @override
  String get quizletCreateDeckImport => 'Ақылды импорт';

  @override
  String get quizletCreateFolderAction => 'Жаңа қалта';

  @override
  String get quizletEmptyTitle => 'Колодалар мен қалталар әзірге жоқ';

  @override
  String get quizletEmptySubtitle =>
      'Колоданы қолмен жасаңыз, сөздер тізімін импорттаңыз немесе қалта құрыңыз';

  @override
  String quizletDeleteDeckConfirm(String title) {
    return '«$title» колодасын барлық карточкаларымен бірге өшіру керек пе?';
  }

  @override
  String quizletDeleteFolderConfirm(String title) {
    return '«$title» қалтасын өшіру керек пе?';
  }

  @override
  String get quizletFolderColorLabel => 'Қалта түсі';

  @override
  String get quizletFolderIconLabel => 'Белгіше';

  @override
  String get quizletEditFolderTitle => 'Қалтаны өңдеу';

  @override
  String get moduleEditDeckAction => 'Колоданы өңдеу';

  @override
  String get moduleDeleteDeckAction => 'Колоданы өшіру';

  @override
  String get moduleEditTermTitle => 'Карточканы өңдеу';

  @override
  String moduleDeleteTermConfirm(String term) {
    return '«$term» карточкасын өшіру керек пе?';
  }

  @override
  String get moduleSearchTermsHint => 'Терминдер бойынша іздеу…';

  @override
  String get moduleFilterAllMastery => 'Барлық күйлер';

  @override
  String get moduleTermImageLabel => 'Карточка суреті (міндетті емес)';

  @override
  String get moduleModeFlashcardsSubtitle => 'Терминдерді қайталау';

  @override
  String get moduleModeLearnSubtitle => 'Бейімделгіш режим';

  @override
  String get moduleModeMatchSubtitle =>
      'Терминдер мен мағыналарды сәйкестендіру';

  @override
  String get moduleModeTestSubtitle => 'Біліміңді тексер';

  @override
  String get moduleOfflineCachedBadge => 'Кэштен';

  @override
  String get deckBuilderCreateTitle => 'Жаңа колода';

  @override
  String get deckBuilderEditTitle => 'Колода конструкторы';

  @override
  String get deckBuilderFolderLabel => 'Қалта (міндетті емес)';

  @override
  String get deckBuilderNoFolder => 'Қалтасыз';

  @override
  String deckBuilderCardsSection(int count) {
    return 'Карточкалар ($count)';
  }

  @override
  String deckBuilderCardNumber(int number) {
    return '$number-карточка';
  }

  @override
  String get deckBuilderAddCard => 'Карточка қосу';

  @override
  String get deckBuilderSwapSides => 'Орындарын ауыстыру';

  @override
  String get deckBuilderSaveCreate => 'Колода құру';

  @override
  String get deckBuilderSaveUpdate => 'Өзгерістерді сақтау';

  @override
  String get deckBuilderErrTitleRequired => 'Колода атауын енгізіңіз';

  @override
  String get deckBuilderErrAtLeastOneCard =>
      'Кемінде бір карточканы толтырыңыз (термин мен анықтама)';

  @override
  String get deckBuilderSavedSuccess => 'Колода сақталды';

  @override
  String get smartImportPickFile => '.txt / .csv таңдау';

  @override
  String smartImportSelectedFile(String name) {
    return 'Файл: $name';
  }

  @override
  String get smartImportCleanupSwitch => 'Жолдарды ақылды тазалау';

  @override
  String get smartImportCleanupHint =>
      'Нөмірлеуді, артық бос орындарды өшіреді және сызықша/табты анықтайды';

  @override
  String get smartImportPresetsLabel => 'Жылдам бөлгіштер';

  @override
  String get smartImportPresetTab => 'Tab';

  @override
  String smartImportCreateModuleButton(int count) {
    return 'Колода құру ($count)';
  }

  @override
  String get smartImportDeckSettingsTitle => 'Жаңа колода параметрлері';

  @override
  String get studySwipeHint => 'Солға: қайталау · оңға: білемін';

  @override
  String get studyRepeatAction => 'Қайталау';

  @override
  String get studySwitchToTyping => 'Жауапты қолмен жазу';

  @override
  String get studySwitchToOptions => 'Нұсқалардан таңдау';

  @override
  String get studySwapFrontBack => 'Карточка жақтарын ауыстыру';

  @override
  String studyMatchPairsProgress(int matched, int total) {
    return 'Табылған жұптар: $matched / $total';
  }

  @override
  String studyMatchTimerLabel(int seconds) {
    return '$seconds с';
  }

  @override
  String studyTestQuestionOf(int current, int total) {
    return 'Сұрақ $current / $total';
  }

  @override
  String get studyTestTrueFalsePrompt => 'Сәйкестік дұрыс па?';

  @override
  String get studyTestTrue => 'Дұрыс';

  @override
  String get studyTestFalse => 'Бұрыс';

  @override
  String get studyTestSubmitButton => 'Тестті тексеру';

  @override
  String studyTestAnsweredProgress(int answered, int total) {
    return 'Жауап берілді: $answered / $total';
  }

  @override
  String get studyTestReviewMistakes => 'Тесттегі қателер';

  @override
  String studyAccuracyLabel(int percent) {
    return 'Дәлдік: $percent%';
  }

  @override
  String get studyRestartSession => 'Қайта өту';

  @override
  String studyHardTermsTitle(int count) {
    return 'Қиын терминдер ($count)';
  }

  @override
  String get studyOfflineQueuedNote =>
      'Офлайн сақталды, желіге қосылғанда синхрондалады';

  @override
  String folderTabModules(int count) {
    return 'Модульдер ($count)';
  }

  @override
  String folderTabTerms(int count) {
    return 'Терминдер ($count)';
  }

  @override
  String get folderCreateModuleButton => 'Модуль құру';

  @override
  String get quizletCreateSheetTitle => 'Құру';

  @override
  String get studyMatchMatchedFeedback => 'Жұп табылды!';

  @override
  String get studyMatchMismatchFeedback => 'Сәйкес келмейді, қайта көріңіз';

  @override
  String get studyStatLearnedLabel => 'Үйренілді';

  @override
  String get studyStatMistakesLabel => 'Қателер';

  @override
  String get deckBuilderVisibilityHint =>
      'Колода басқа қолданушыларға көрінеді';

  @override
  String profileLevelFull(int level) {
    return '$level-деңгей';
  }

  @override
  String get profileStreakSubtitle => 'Серия';

  @override
  String get profileActivityCalendarTitle => 'Күнтізбе';

  @override
  String get profileActivityCalendarSubtitle => 'Белсенділік';

  @override
  String get profileDetailedStatsAction => 'Толығырақ';

  @override
  String get profileStatCourses => 'Курс';

  @override
  String get profileStatStudyTime => 'Оқуда';

  @override
  String get profileStatAvgScore => 'Орташа балл';

  @override
  String get profileLearningStatsTitle => 'Оқу статистикасы';

  @override
  String get profileCompletedCoursesLabel => 'Өтілген курстар';

  @override
  String get profileMasteredWordsLabel => 'Үйренілген сөздер';

  @override
  String get profileLessonsCompletedLabel => 'Аяқталған сабақтар';

  @override
  String get profileStudyTimeLabel => 'Оқу уақыты';

  @override
  String profileDurationHoursMinutes(int hours, int minutes) {
    return '$hours сағ $minutes мин';
  }

  @override
  String profileDurationMinutesOnly(int minutes) {
    return '$minutes мин';
  }

  @override
  String get profileCourseProgressTitle => 'Курстар бойынша ілгерілеу';

  @override
  String get profileSeeAllAction => 'Барлығын көру';

  @override
  String get profileShowLessAction => 'Жиыру';

  @override
  String get profileAchievementsTitle => 'Жетістіктер';

  @override
  String get profileAllAchievementsAction => 'Барлық жетістіктер';

  @override
  String profileAchievementsProgress(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String get profileUpdatedSuccess => 'Профиль жаңартылды';

  @override
  String get profileAvatarSectionLabel => 'Профиль фотосы';

  @override
  String get profileGuestBannerTitle => 'Қонақ аккаунты';

  @override
  String get profileGuestBannerSubtitle =>
      'Прогресс пен жетістіктерді сақтау үшін поштаны байланыстырыңыз';

  @override
  String get profileGuestUpgradeAction => 'Байланыстыру';

  @override
  String get profileQuickSettingsTitle => 'Жылдам баптаулар';

  @override
  String get profileAllSettingsAction => 'Барлық баптаулар';

  @override
  String get achFirstCourseTitle => 'Алғашқы курс';

  @override
  String get achFirstCourseDesc => 'Алғашқы курсыңызды аяқтаңыз';

  @override
  String get achStreak7Title => '7 күндік серия';

  @override
  String get achStreak7Desc => '7 күн қатарынан оқыңыз';

  @override
  String get achCourses5Title => '5 курс';

  @override
  String get achCourses5Desc => '5 курсты толық өтіңіз';

  @override
  String get achLessons50Title => '50 сабақ';

  @override
  String get achLessons50Desc => '50 бес минуттық сабақты аяқтаңыз';

  @override
  String get achWords1000Title => '1000 сөз';

  @override
  String get achWords1000Desc => 'Карточкаларда 1000 терминді меңгеріңіз';

  @override
  String get achMistakesFixerTitle => 'Қатемен жұмыс шебері';

  @override
  String get achMistakesFixerDesc => '10 қатені түзетіңіз';

  @override
  String get activityTitle => 'Белсенділік';

  @override
  String get activityTabCalendar => 'Күнтізбе';

  @override
  String get activityTabStats => 'Статистика';

  @override
  String get activityCurrentStreakLabel => 'Ағымдағы серия';

  @override
  String get activityPeriodWeek => '7 күн ішінде';

  @override
  String get activityPeriodMonth => '30 күн ішінде';

  @override
  String get activityPeriodYear => '1 жыл ішінде';

  @override
  String get activityNoActivityOnDay => 'Бұл күні сабақ болған жоқ';

  @override
  String activityDaySummary(
    String date,
    int lessons,
    int cards,
    int minutes,
    int xp,
  ) {
    return '$date · $lessons саб. · $cards карт. · $minutes мин · +$xp XP';
  }

  @override
  String get activityChartTitle => 'Белсенділік графигі';

  @override
  String get activityMinutesUnit => 'мин';

  @override
  String get activityWeekdayMon => 'Дс';

  @override
  String get activityWeekdayTue => 'Сс';

  @override
  String get activityWeekdayWed => 'Ср';

  @override
  String get activityWeekdayThu => 'Бс';

  @override
  String get activityWeekdayFri => 'Жм';

  @override
  String get activityWeekdaySat => 'Сб';

  @override
  String get activityWeekdaySun => 'Жс';

  @override
  String get activityMonthJan => 'Қаңтар';

  @override
  String get activityMonthFeb => 'Ақпан';

  @override
  String get activityMonthMar => 'Наурыз';

  @override
  String get activityMonthApr => 'Сәуір';

  @override
  String get activityMonthMay => 'Мамыр';

  @override
  String get activityMonthJun => 'Маусым';

  @override
  String get activityMonthJul => 'Шілде';

  @override
  String get activityMonthAug => 'Тамыз';

  @override
  String get activityMonthSep => 'Қыркүйек';

  @override
  String get activityMonthOct => 'Қазан';

  @override
  String get activityMonthNov => 'Қараша';

  @override
  String get activityMonthDec => 'Желтоқсан';

  @override
  String get walletBuyCoinsTitle => 'Тиын сатып алу';

  @override
  String get walletBuyCoinsSubtitle =>
      'Курстар генерациялау, модульдерді ашу және басқа мүмкіндіктерге арналған ішкі валюта.';

  @override
  String get walletBuyAction => 'Сатып алу';

  @override
  String get walletPopularBadge => 'Танымал';

  @override
  String walletCoinsAmount(int coins) {
    return '$coins тиын';
  }

  @override
  String get walletPackSubtitle100 => 'Бастау үшін';

  @override
  String get walletPackSubtitle300 => 'Тиімді жинақ';

  @override
  String get walletPackSubtitle600 => 'Көбірек мүмкіндік';

  @override
  String get walletPackSubtitle1200 => 'Белсенді оқу үшін';

  @override
  String get walletPackSubtitle2500 => 'Максималды пайда';

  @override
  String get settingsSyncSection => 'Синхрондау және кэш';

  @override
  String get settingsConnectionOnline => 'Желіде';

  @override
  String get settingsConnectionOffline => 'Желі жоқ';

  @override
  String settingsCachedSummary(int courses, int modules) {
    return 'Кэштегі курстар: $courses · Модульдер: $modules';
  }

  @override
  String settingsPendingSyncCount(int count) {
    return 'Синхрондауды күтуде: $count';
  }

  @override
  String get settingsAllSyncedLabel => 'Барлық деректер синхрондалды';

  @override
  String get settingsSyncNowButton => 'Синхрондау';

  @override
  String get settingsClearCacheButton => 'Кэшті тазалау';

  @override
  String get settingsClearCacheTitle => 'Офлайн-кэшті тазалау керек пе?';

  @override
  String get settingsClearCacheMessage =>
      'Жүктелген курстар мен карточкалар кэші құрылғыдан өшіріледі. Жіберілмеген нәтижелер сақталады.';

  @override
  String get settingsCacheClearedSuccess => 'Офлайн-кэш тазаланды';

  @override
  String get settingsSyncCompletedSuccess => 'Синхрондау аяқталды';

  @override
  String get settingsAboutTitle => 'Қосымша туралы';

  @override
  String get settingsAboutDescription =>
      'MicroStep: микрооқыту қосымшасы, 5 минуттық сабақтар, ЖИ-курстар және терминдер карточкалары.';

  @override
  String settingsVersionLabel(String version) {
    return 'Нұсқа $version';
  }

  @override
  String get logoutConfirmTitle => 'Аккаунттан шығу керек пе?';

  @override
  String get logoutConfirmMessage =>
      'Бұл құрылғыдағы жергілікті сессия мен офлайн-кэш тазаланады.';

  @override
  String get logoutConfirmButton => 'Шығу';

  @override
  String get settingsGuestUpgradeTitle => 'Қонақ аккаунтын сақтау';

  @override
  String get settingsGuestUpgradeSubtitle =>
      'Прогресті тұрақты аккаунтқа көшіру үшін пошта мен кіру деректерін енгізіңіз.';

  @override
  String get settingsEmailBoundSuccess => 'Пошта сәтті байланыстырылды';

  @override
  String get authLoginHeading => 'Аккаунтқа кіру';

  @override
  String get authLoginSubtitle => 'Оқуды жалғастыр және прогресіңді бақыла';

  @override
  String get authRegisterHeading => 'Аккаунт құру';

  @override
  String get authRegisterSubtitle => 'Бүгіннен бастап қосыл және оқуды баста';

  @override
  String get authInvalidEmailFormat => 'Дұрыс пошта мекенжайын енгізіңіз';

  @override
  String get authPasswordResetHint =>
      'Қалпына келтіру кодын алу үшін email енгізіңіз, содан кейін жаңа құпиясөз орнатыңыз.';

  @override
  String get authTermsNotice =>
      'Аккаунт құру арқылы сіз MicroStep пайдалану шарттарын қабылдайсыз.';

  @override
  String get studyOverrideCorrectAction => 'Мен дұрыс жауап бердім';

  @override
  String get navHome => 'Басты';

  @override
  String get navCards => 'Карточкалар';

  @override
  String get homeDailySummaryTitle => 'Күн қорытындысы';

  @override
  String get homeActivityChartHint => 'Толық статистика үшін басыңыз';

  @override
  String get homeRecommendedCoursesTitle => 'Сізге арналған курстар';

  @override
  String get homeAllCoursesAction => 'Барлық курстар';

  @override
  String get homeContinueEmptyTitle => '5 минуттық сабақтан бастаңыз';

  @override
  String get homeContinueEmptySubtitle =>
      'Каталогтан курс таңдаңыз немесе ЖИ арқылы жасаңыз';

  @override
  String homeXpTotalLabel(int xp) {
    return '$xp XP';
  }

  @override
  String get coursesSegmentAll => 'Барлығы';

  @override
  String get coursesSegmentMine => 'Менікі';

  @override
  String get coursesSegmentBookmarked => 'Бетбелгілер';

  @override
  String get coursesCreateSheetTitle => 'Курс құру';

  @override
  String get onboardingModesBadge => '4 режим';

  @override
  String get settingsAddReminder => 'Еске салғыш қосу';

  @override
  String get settingsReminderDuplicate =>
      'Бұл уақытқа еске салғыш бұрыннан бар';

  @override
  String get homeCoursesEmptyTitle => 'Әзірге курстар жоқ';

  @override
  String get homeCoursesEmptySubtitle =>
      'Мұнда сіздің курстарыңыз пайда болады';

  @override
  String get authTagline => 'Күніне 5 минут оқыңыз';

  @override
  String get authGuestHint =>
      'Қонақ режимінде каталогты қарауға болады, бірақ курстарды өтуге болмайды';

  @override
  String get guestModeTitle => 'Қонақ режимі';

  @override
  String get guestBannerHomeTitle => 'Оқуды бастау үшін кіріңіз';

  @override
  String get guestBannerHomeSubtitle =>
      'Прогресті, күндер сериясын сақтап, марапаттар алыңыз';

  @override
  String get guestCourseBlockedNotice =>
      'Қонақ режимінде курстарды өтуге болмайды';

  @override
  String get guestSignInToStart => 'Бастау үшін кіру';

  @override
  String get guestSignInToSaveProgress => 'Прогресті сақтау үшін кіріңіз';

  @override
  String get guestProfileDescription =>
      'Прогресті, серияны, XP және ₸ монеталарды сақтау үшін кіріңіз';

  @override
  String get guestSettingsDescription =>
      'Курстарды өту және прогресті бұлтта сақтау үшін аккаунтқа кіріңіз';

  @override
  String get guestAvailableAfterLogin => 'Кіргеннен кейін қолжетімді';

  @override
  String get guestAuthPromptTitle => 'Аккаунтқа кіру қажет';

  @override
  String get guestAuthPromptBody =>
      'Курстарды өту, прогресті сақтау және материал жасау үшін кіріңіз немесе тіркеліңіз.';

  @override
  String get coursesCreateButtonShort => 'Жасау';

  @override
  String get foldersCreateButtonShort => 'Қалта';

  @override
  String get foldersTabExplore => 'Шолу';

  @override
  String foldersMistakesBanner(int count) {
    return 'Қателермен жұмыс • $count термин';
  }

  @override
  String get moduleWordsImportAction => 'Сөздер / Импорт';

  @override
  String get moduleStudyAction => 'Модульді оқу';

  @override
  String moduleAllWordsCount(int count) {
    return 'Барлық сөздер ($count)';
  }

  @override
  String moduleFavoritesCount(int count) {
    return '★ Таңдаулылар ($count)';
  }

  @override
  String get mistakesRepeatRemaining => 'Қалғандарын қайталау';

  @override
  String get settingsLearningSection => 'Оқу';

  @override
  String get settingsThemeRowLabel => 'Тақырып';

  @override
  String get settingsThemeAutoShort => 'Авто';

  @override
  String get settingsLanguageRowLabel => 'Тіл';

  @override
  String profileXpToNextLevel(int xp, int level) {
    return '$level-деңгейге дейін $xp XP';
  }

  @override
  String courseBuyAndStart(int coins) {
    return '$coins ₸ сатып алу';
  }

  @override
  String get battlesTitle => 'Шайқастар';

  @override
  String get homeBattlesSubtitle => 'Нақты ойыншылармен онлайн-викториналар';

  @override
  String get battleJoinByCodeButton => 'Кодпен кіру';

  @override
  String get battleJoinByCodeTitle => 'Бөлме коды арқылы кіру';

  @override
  String get battleJoinRoomAction => 'Бөлмеге кіру';

  @override
  String get battleRoomCodeLabel => 'Бөлме коды';

  @override
  String get battleRoomCodeHint => '4 сан';

  @override
  String get battleRefreshTooltip => 'Тізімді жаңарту';

  @override
  String get battleTabOpenRooms => 'Ашық бөлмелер';

  @override
  String get battleTabPublic => 'Ашық макеттер';

  @override
  String get battleTabMine => 'Менікі';

  @override
  String get battleCreateBattlefieldAction => 'Алаң құру';

  @override
  String get battleOpenRoomsEmptyTitle => 'Ашық бөлмелер әзірге жоқ';

  @override
  String get battleOpenRoomsEmptySubtitle =>
      'Тізімді кейінірек жаңартыңыз немесе макеттен өз бөлмеңізді ашыңыз';

  @override
  String get battlePublicEmptyTitle => 'Ашық шайқас алаңдары әзірге жоқ';

  @override
  String get battlePublicEmptySubtitle =>
      'Алғашқы шайқас алаңын жасап, басқа ойыншыларға ашыңыз';

  @override
  String get battleMineEmptyTitle => 'Сізде әзірге шайқас алаңдары жоқ';

  @override
  String get battleMineEmptySubtitle =>
      'Сұрақтар жинағын қолмен немесе ЖИ көмегімен жасаңыз';

  @override
  String battleHostLabel(String host) {
    return 'Жүргізуші: $host';
  }

  @override
  String battleAuthorLabel(String author) {
    return 'Автор: $author';
  }

  @override
  String battleOpenRoomMeta(int current, int max, int seconds, String scoring) {
    return '$current / $max · $seconds с · $scoring';
  }

  @override
  String battleQuestionsCount(int count) {
    return '$count сұрақ';
  }

  @override
  String battleSecondsShort(int seconds) {
    return '$seconds с';
  }

  @override
  String get battleScoringSpeed => 'Жылдамдық';

  @override
  String get battleScoringFixed => 'Тұрақты';

  @override
  String get battleVisibilityPublic => 'Ашық';

  @override
  String get battleVisibilityCode => 'Кодпен';

  @override
  String get battleDifficultyMixed => 'Аралас';

  @override
  String get battleDifficultyEasy => 'Жеңіл';

  @override
  String get battleDifficultyMedium => 'Орташа';

  @override
  String get battleDifficultyHard => 'Қиын';

  @override
  String get battleOfflineTitle => 'Интернет байланысы қажет';

  @override
  String get battleOfflineSubtitle =>
      'Онлайн-шайқастар тек нақты ойыншылармен нақты уақытта өтеді.';

  @override
  String get battlefieldDetailTitle => 'Шайқас алаңы';

  @override
  String get battlePublicRoomToggle => 'Ашық бөлме';

  @override
  String get battlePublicRoomHintOn => 'Бөлме ашық бөлмелер тізімінде көрінеді';

  @override
  String get battlePublicRoomHintOff => 'Кіру тек 4 таңбалы код арқылы';

  @override
  String get battleCreateRoomButton => 'Бөлме құру';

  @override
  String battleDetailMetaLine(
    int questions,
    int answerSec,
    int pickSec,
    String scoring,
  ) {
    return '$questions сұрақ · жауап $answerSec с · таңдау $pickSec с · $scoring';
  }

  @override
  String battleDetailMaxQuestions(int maxQuestions) {
    return '$maxQuestions раундқа дейін';
  }

  @override
  String get battleDeleteConfirmTitle => 'Шайқас алаңын жою керек пе?';

  @override
  String get battleDeleteConfirmMessage =>
      'Макет және оның сұрақтары қайтарымсыз жойылады.';

  @override
  String get battleDeletedSuccess => 'Шайқас алаңы жойылды';

  @override
  String get battleMoreActionsTooltip => 'Әрекеттер';

  @override
  String get battleEditorCreateTitle => 'Жаңа шайқас алаңы';

  @override
  String get battleEditorEditTitle => 'Алаңды өңдеу';

  @override
  String get battleEditorTitleLabel => 'Шайқас алаңының атауы';

  @override
  String get battleEditorTitleHint => 'Мысалы: SQL негіздері';

  @override
  String get battleEditorDescriptionLabel => 'Сипаттама (міндетті емес)';

  @override
  String get battleEditorSettingsTitle => 'Матч баптаулары';

  @override
  String get battleEditorAnswerTimeLabel => 'Жауап беру уақыты';

  @override
  String get battleEditorPickTimeLabel => 'Сұрақ таңдау уақыты';

  @override
  String get battleEditorScoringLabel => 'Ұпай есептеу';

  @override
  String get battleEditorVisibilityLabel => 'Макеттің көрінуі';

  @override
  String get battleEditorMaxQuestionsLabel =>
      'Матчтағы макс. сұрақ (міндетті емес)';

  @override
  String get battleEditorMaxQuestionsHint =>
      'Барлық сұрақ үшін бос қалдырыңыз (3..100)';

  @override
  String battleEditorQuestionsHeader(int count) {
    return 'Сұрақтар ($count)';
  }

  @override
  String battleEditorQuestionNumber(int number) {
    return 'Сұрақ $number';
  }

  @override
  String get battleEditorQuestionTextLabel => 'Сұрақ мәтіні';

  @override
  String get battleEditorPickerLabel => 'Карточка белгісі (міндетті емес)';

  @override
  String get battleEditorPickerLabelHint => 'Спойлерсіз қысқа тақырып белгісі';

  @override
  String battleEditorOptionLabel(int number) {
    return 'Нұсқа $number';
  }

  @override
  String get battleEditorMarkCorrectTooltip => 'Дұрыс жауап ретінде белгілеу';

  @override
  String get battleEditorRemoveOptionTooltip => 'Нұсқаны жою';

  @override
  String get battleEditorRemoveQuestionTooltip => 'Сұрақты жою';

  @override
  String get battleEditorAddOption => 'Нұсқа қосу';

  @override
  String get battleEditorAddQuestion => 'Сұрақ қосу';

  @override
  String get battleEditorCreateSubmit => 'Алаңды құру';

  @override
  String get battleEditorSaveSubmit => 'Өзгерістерді сақтау';

  @override
  String get battleEditorSavedSuccess => 'Шайқас алаңы сақталды';

  @override
  String battleCounterCharsWords(
    int chars,
    int maxChars,
    int words,
    int maxWords,
  ) {
    return '$chars/$maxChars таңба · $words/$maxWords сөз';
  }

  @override
  String get battleAiGenerateButton => 'ЖИ арқылы жасау';

  @override
  String get battleAiSheetTitle => 'ЖИ сұрақ генерациясы';

  @override
  String battleAiBalanceLabel(int balance) {
    return 'Баланс: $balance';
  }

  @override
  String get battleAiTopicLabel => 'Сұрақтар тақырыбы';

  @override
  String get battleAiTopicHint => 'Кемінде 3 таңба';

  @override
  String get battleAiDescLabel => 'Нақтылау (міндетті емес)';

  @override
  String battleAiQuestionCountLabel(int count) {
    return 'Сұрақтар саны: $count';
  }

  @override
  String get battleAiOptionsCountLabel => 'Сұраққа нұсқалар саны';

  @override
  String get battleAiDifficultyLabel => 'Күрделілік';

  @override
  String battleAiConfirmButton(int cost) {
    return 'Жасау · $cost';
  }

  @override
  String get battleAiGeneratingLabel => 'Жасалуда...';

  @override
  String battleAiQuestionsAdded(int count) {
    return 'Қосылған сұрақтар: $count';
  }

  @override
  String get battleConnectingLabel => 'Бөлмеге қосылуда...';

  @override
  String get battleTapToCopyCode => 'Кодты көшіру үшін басыңыз';

  @override
  String get battleCodeCopied => 'Бөлме коды көшірілді';

  @override
  String battleTtlRemaining(int minutes) {
    return '$minutes мин қалды';
  }

  @override
  String battleParticipantsHeader(int current, int max) {
    return 'Қатысушылар ($current / $max)';
  }

  @override
  String get battleYouLabel => 'Сіз';

  @override
  String get battleHostBadge => 'Жүргізуші';

  @override
  String get battleStartMatchButton => 'Ойынды бастау';

  @override
  String get battleNeedTwoPlayersHint => 'Бастау үшін кемінде 2 ойыншы қажет';

  @override
  String get battleWaitingForHost => 'Жүргізушінің бастауын күтуде';

  @override
  String get battleGetReadyLabel => 'Дайындалыңыз';

  @override
  String battleTotalRoundsLabel(int total) {
    return 'Раундтар: $total';
  }

  @override
  String battleRoundProgress(int current, int total) {
    return 'Сұрақ $current / $total';
  }

  @override
  String battleAnsweredProgress(int answered, int total) {
    return 'Жауап берді $answered/$total';
  }

  @override
  String battleScoreCompact(int score) {
    return '$score ұпай';
  }

  @override
  String battleRoundPointsEarned(int points) {
    return 'Дұрыс! +$points ұпай';
  }

  @override
  String get battleRoundWrongAnswer => 'Қате жауап';

  @override
  String get battleRoundNoAnswer => 'Уақыт аяқталды';

  @override
  String get battlePickNextTitle => 'Келесі сұрақты таңдаңыз';

  @override
  String battleCardNumber(int number) {
    return 'Сұрақ #$number';
  }

  @override
  String battleOtherPlayerPicking(String name) {
    return '$name ойыншысы келесі сұрақты таңдап жатыр';
  }

  @override
  String get battleMatchFinishedTitle => 'Шайқас қорытындысы';

  @override
  String battleWinnerLabel(String names) {
    return 'Жеңімпаз: $names';
  }

  @override
  String battleCorrectCount(int correct, int total) {
    return 'Дұрыс: $correct / $total';
  }

  @override
  String get battleRematchButton => 'Реванш';

  @override
  String get battleExitButton => 'Шығу';

  @override
  String get battleWaitingForRematchHint => 'Жүргізуші реванш бастай алады';

  @override
  String get battleLeaveMatchTitle => 'Матчтан шығу керек пе?';

  @override
  String get battleLeaveMatchMessage =>
      'Қазір шықсаңыз, матч барлық қатысушылар үшін тоқтайды.';

  @override
  String get battleLeaveConfirmButton => 'Матчтан шығу';

  @override
  String battleMatchCancelledPlayerLeft(String name) {
    return 'Матч тоқтатылды: $name ойыншысы бөлмеден шықты';
  }

  @override
  String get battleMatchCancelledGeneric => 'Матч тоқтатылды';

  @override
  String get battleConnectionLostMatch =>
      'Бөлмемен байланыс үзілді. Матч тоқтатылды.';

  @override
  String get battleErrInsufficientBalance =>
      'Генерация үшін монета жеткіліксіз';

  @override
  String get battleErrAiRateLimited =>
      'Келесі сұраныс алдында бірнеше секунд күтіңіз';

  @override
  String get battleErrAiBusy => 'Генерация орындалуда, нәтижені күтіңіз';

  @override
  String get battleErrAiGenerationFailed =>
      'Сұрақтарды жасау мүмкін болмады. Монеталар қайтарылды.';

  @override
  String get battleErrAiUnavailable => 'ЖИ-генерация қазір қолжетімсіз';

  @override
  String get battleErrAiTopicTooShort =>
      'Тақырып кемінде 3 таңбадан тұруы керек';

  @override
  String get battleErrAiTopicTooLong => 'Тақырып 150 таңбадан аспауы керек';

  @override
  String get battleErrRoomNotFound => 'Мұндай кодпен бөлме табылмады';

  @override
  String get battleErrRoomExpired => 'Бөлменің уақыты аяқталды';

  @override
  String get battleErrMatchStarted => 'Бұл бөлмеде матч басталып кетті';

  @override
  String get battleErrRoomFull => 'Бөлмеде бос орын қалмады';

  @override
  String get battleErrBattlefieldNotFound => 'Шайқас алаңы табылмады';

  @override
  String get battleErrForbidden => 'Бұл әрекетке құқығыңыз жоқ';

  @override
  String get battleErrUnauthorized => 'Жалғастыру үшін аккаунтқа кіріңіз';

  @override
  String get battleErrAuthExpired =>
      'Сессия аяқталды немесе жарамсыз. Аккаунтқа қайта кіріңіз.';

  @override
  String get battleErrNotEnoughQuestions =>
      'Шайқас алаңында кемінде 3 сұрақ болуы керек';

  @override
  String get battleErrNotEnoughPlayers => 'Бастау үшін кемінде 2 ойыншы қажет';

  @override
  String get battleErrNotHost => 'Бұл әрекет тек жүргізушіге қолжетімді';

  @override
  String get battleErrAlreadyAnswered => 'Бұл сұраққа жауап жіберіліп қойған';

  @override
  String get battleErrGeneric =>
      'Сұранысты орындау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get battleValTitleRequired => 'Шайқас алаңының атауын енгізіңіз';

  @override
  String get battleValMaxQuestionsRange =>
      'Сұрақтар шегі 3 пен 100 аралығында болуы керек';

  @override
  String battleValQuestionTextEmpty(int number) {
    return 'Сұрақ $number: сұрақ мәтінін енгізіңіз';
  }

  @override
  String battleValQuestionTextLimit(int number) {
    return 'Сұрақ $number: шектен асты (350 таңба / 50 сөз)';
  }

  @override
  String battleValPickerLabelLimit(int number) {
    return 'Сұрақ $number: белгі 25 таңбадан немесе 3 сөзден асты';
  }

  @override
  String battleValOptionEmpty(int number) {
    return 'Сұрақ $number: барлық жауап нұсқаларын толтырыңыз';
  }

  @override
  String battleValOptionLimit(int number) {
    return 'Сұрақ $number: нұсқа 400 таңба / 50 сөзден асты';
  }

  @override
  String battleValOptionsDuplicate(int number) {
    return 'Сұрақ $number: жауап нұсқалары қайталанбауы керек';
  }

  @override
  String get accountSettingsTitle => 'Аккаунт деректері';

  @override
  String get accountPersonalInfoSection => 'Жеке деректер';

  @override
  String get accountSecuritySection => 'Қауіпсіздік және құпиясөз';

  @override
  String get accountPasswordSectionSubtitle =>
      'Аккаунтты қорғау үшін ағымдағы құпиясөзді енгізіп, жаңасын орнатыңыз';

  @override
  String get accountEmailOptionalLabel => 'Электрондық пошта (міндетті емес)';

  @override
  String get accountCurrentPasswordLabel => 'Ағымдағы құпиясөз';

  @override
  String get accountSaveProfileButton => 'Деректерді сақтау';

  @override
  String get accountChangePasswordButton => 'Құпиясөзді өзгерту';

  @override
  String get accountPasswordChangedSuccess => 'Құпиясөз сәтті өзгертілді';

  @override
  String get accountPasswordSameAsCurrent =>
      'Жаңа құпиясөз ағымдағыдан өзгеше болуы керек';

  @override
  String get accountUsernameTooShort => 'Кемінде 3 таңба';

  @override
  String get lessonEditorVideoTitle => 'Сабақ бейнесі';

  @override
  String get lessonVideoUrlLabel => 'Бейне сілтемесі (міндетті емес)';

  @override
  String get lessonVideoUrlHint => 'https://youtube.com/watch?v=...';

  @override
  String get lessonVideoInvalidUrl =>
      'Дұрыс сілтеме енгізіңіз (http:// немесе https://)';

  @override
  String get lessonWatchVideoButton => 'Бейнені көру';

  @override
  String get lessonVideoCopyLinkTooltip => 'Сілтемені көшіру';

  @override
  String get lessonVideoLinkCopied => 'Бейне сілтемесі көшірілді';

  @override
  String get lessonVideoOpenError => 'Бейне сілтемесін ашу мүмкін болмады';

  @override
  String get lessonVideoBadge => 'Бейне';

  @override
  String get lessonContentOrVideoRequired =>
      'Теория мәтінін немесе бейне сілтемесін қосыңыз';
}
