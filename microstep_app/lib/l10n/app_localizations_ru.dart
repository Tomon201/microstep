// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'MicroStep';

  @override
  String get navCourses => 'Курсы';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navFolders => 'Папки';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get continueLearning => 'Продолжить';

  @override
  String get mistakesWorkoutTitle => 'Работа над ошибками';

  @override
  String get mistakesEmptyTitle => 'Ошибок нет, отличная работа!';

  @override
  String get mistakesEmptySubtitle =>
      'Продолжайте проходить 5-минутные уроки и карточки терминов.';

  @override
  String get topCoursesTitle => 'Топ курсов';

  @override
  String get coursesEmptyTitle => 'Курсы пока не найдены';

  @override
  String get coursesEmptyCta => 'Создать курс';

  @override
  String get foldersEmptyTitle => 'Папок пока нет';

  @override
  String get foldersEmptyCta => 'Создать папку';

  @override
  String get favoritesEmptyTitle => 'В избранном пока нет слов';

  @override
  String get reviewsEmptyTitle => 'Пока нет отзывов. Станьте первым!';

  @override
  String get saveLessonTermsToCards => 'Сохранить термины из урока в карточки';

  @override
  String get repeatHardTerms => 'Повторить сложные';

  @override
  String get studyAllTerms => 'Учить все слова';

  @override
  String get studyOnlyFavorites => 'Только избранные';

  @override
  String get modeFlashcards => 'Карточки';

  @override
  String get modeLearn => 'Заучивание';

  @override
  String get modeMatch => 'Подбор';

  @override
  String get modeTest => 'Тест';

  @override
  String get masteryNew => 'Новые';

  @override
  String get masteryLearning => 'В процессе';

  @override
  String get masteryMastered => 'Выучено';

  @override
  String get aiStepPlanning => 'Составляем план…';

  @override
  String get aiStepWritingLessons => 'Пишем уроки 1–5…';

  @override
  String get aiStepDone => 'Готово';

  @override
  String get retryAction => 'Повторить';

  @override
  String get errorNetwork =>
      'Нет подключения к интернету. Доступны скачанные курсы и карточки.';

  @override
  String get errorServerColdStart =>
      'Сервер просыпается или временно недоступен. Попробуйте ещё раз.';

  @override
  String get errorAiInvalidResponse =>
      'Не удалось распознать ответ ИИ. Попробуйте уточнить тему.';

  @override
  String get errorUnauthorized => 'Сессия истекла. Войдите в аккаунт снова.';

  @override
  String get authSubtitle => '5-минутные уроки, ИИ-курсы и карточки терминов';

  @override
  String get authLoginTab => 'Вход';

  @override
  String get authRegisterTab => 'Регистрация';

  @override
  String get authUsernameLabel => 'Логин';

  @override
  String get authPasswordLabel => 'Пароль';

  @override
  String get authDisplayNameLabel => 'Имя (необязательно)';

  @override
  String get authEmailOptionalLabel =>
      'Почта для восстановления (необязательно)';

  @override
  String get authLoginButton => 'Войти';

  @override
  String get authRegisterButton => 'Создать аккаунт';

  @override
  String get authForgotPassword => 'Забыли пароль?';

  @override
  String get authResetPasswordTitle => 'Восстановление пароля';

  @override
  String get authEmailLabel => 'Электронная почта';

  @override
  String get authSendResetToken => 'Отправить код';

  @override
  String get authResetTokenLabel => 'Код сброса';

  @override
  String get authNewPasswordLabel => 'Новый пароль';

  @override
  String get authResetPasswordButton => 'Сбросить пароль';

  @override
  String get authFieldRequired => 'Заполните это поле';

  @override
  String get authPasswordTooShort => 'Минимум 6 символов';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonEdit => 'Редактировать';

  @override
  String get commonCreate => 'Создать';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonNext => 'Далее';

  @override
  String get commonFinish => 'Завершить';

  @override
  String get commonCheck => 'Проверить';

  @override
  String get commonSearch => 'Поиск…';

  @override
  String get commonPublic => 'Публичный';

  @override
  String get commonPrivate => 'Приватный';

  @override
  String get commonFree => 'Бесплатно';

  @override
  String get commonCoinsShort => 'монет';

  @override
  String get commonMinutesShort => 'мин';

  @override
  String commonLessonsCount(int count) {
    return '$count ур.';
  }

  @override
  String commonTermsCount(int count) {
    return '$count слов';
  }

  @override
  String commonModulesCount(int count) {
    return '$count мод.';
  }

  @override
  String commonLevelShort(int level) {
    return 'Ур. $level';
  }

  @override
  String commonXpAwarded(int xp) {
    return '+$xp XP';
  }

  @override
  String get coursesAllTitle => 'Все курсы';

  @override
  String get coursesSearchHint => 'Поиск курсов…';

  @override
  String get coursesSortNewest => 'Новые';

  @override
  String get coursesSortTop => 'По рейтингу';

  @override
  String get coursesSortFree => 'Бесплатные';

  @override
  String get coursesFilterMine => 'Мои';

  @override
  String get coursesCreateManual => 'Создать курс вручную';

  @override
  String get coursesCreateWithAi => 'Создать курс с ИИ';

  @override
  String get coursesAiBadge => 'ИИ';

  @override
  String get coursesOfflineBadge => 'Оффлайн';

  @override
  String coursesPendingMistakes(int count) {
    return 'Есть ошибки ($count): быстрая тренировка 2 мин';
  }

  @override
  String get coursesOpenButton => 'Открыть';

  @override
  String get coursesEnrollButton => 'Записаться на курс';

  @override
  String get coursesEnrolledLabel => 'Вы записаны';

  @override
  String get coursesDownloadOffline => 'Скачать оффлайн';

  @override
  String get coursesDownloadedOffline => 'Доступно оффлайн';

  @override
  String get coursesLessonsSection => 'Уроки курса';

  @override
  String get coursesNoLessonsYet => 'В курсе пока нет уроков';

  @override
  String get coursesReviewsSection => 'Комментарии и оценки';

  @override
  String get coursesWriteReview => 'Оставить отзыв';

  @override
  String get coursesEditReview => 'Изменить отзыв';

  @override
  String get coursesReviewHint => 'Поделитесь впечатлением о курсе…';

  @override
  String get coursesSubmitReview => 'Отправить отзыв';

  @override
  String coursesAuthorPrefix(String name) {
    return 'Автор: $name';
  }

  @override
  String coursesProgressLabel(int percent) {
    return 'Прогресс: $percent%';
  }

  @override
  String get difficultyBeginner => 'Начальный';

  @override
  String get difficultyIntermediate => 'Средний';

  @override
  String get difficultyAdvanced => 'Продвинутый';

  @override
  String get lessonTheoryTitle => 'Теория';

  @override
  String get lessonKeyTermsTitle => 'Ключевые термины урока';

  @override
  String get lessonStartQuiz => 'Перейти к проверке';

  @override
  String get lessonCompleteWithoutQuiz => 'Завершить урок';

  @override
  String lessonQuestionProgress(int current, int total) {
    return 'Вопрос $current из $total';
  }

  @override
  String get lessonTypeAnswerHint => 'Введите ваш ответ…';

  @override
  String get lessonCorrectFeedback => 'Правильно!';

  @override
  String lessonWrongFeedback(String answer) {
    return 'Неверно. Правильный ответ: $answer';
  }

  @override
  String get lessonCompletedTitle => 'Урок пройден!';

  @override
  String lessonScoreLabel(int score, int maxScore) {
    return 'Результат: $score / $maxScore';
  }

  @override
  String lessonMistakesRecorded(int count) {
    return 'Ошибок добавлено в тренировку: $count';
  }

  @override
  String lessonTermsExportedSuccess(String title) {
    return 'Термины сохранены в модуль «$title»';
  }

  @override
  String get lessonModuleTitleHint => 'Название нового модуля карточек';

  @override
  String get lessonBackToCourse => 'Вернуться к курсу';

  @override
  String get courseEditorTitle => 'Создание курса';

  @override
  String get courseTitleLabel => 'Название курса';

  @override
  String get courseDescriptionLabel => 'Описание';

  @override
  String get courseCoverUrlLabel => 'URL обложки (необязательно)';

  @override
  String get courseCategoryLabel => 'Категория';

  @override
  String get courseTagsLabel => 'Теги (через запятую)';

  @override
  String get courseDifficultyLabel => 'Сложность';

  @override
  String get coursePriceCoinsLabel => 'Стоимость (монеты, 0 = бесплатно)';

  @override
  String get coursePublicSwitch => 'Опубликовать для всех';

  @override
  String get courseAddLessonButton => 'Добавить занятие';

  @override
  String get coursePublishButton => 'Сохранить курс';

  @override
  String get lessonEditorTitle => 'Занятие';

  @override
  String get lessonTitleLabel => 'Название урока';

  @override
  String get lessonMinutesLabel => 'Длительность (мин)';

  @override
  String get lessonTheoryLabel => 'Текст теории (Markdown)';

  @override
  String get lessonQuizzesSection => 'Проверочные задания';

  @override
  String get lessonAddQuizButton => 'Добавить вопрос';

  @override
  String get lessonQuizPromptLabel => 'Текст вопроса';

  @override
  String get lessonQuizTypeLabel => 'Тип задания';

  @override
  String get lessonQuizTypeSingle => 'Один вариант';

  @override
  String get lessonQuizTypeMultiple => 'Несколько вариантов';

  @override
  String get lessonQuizTypeTrueFalse => 'Верно / Неверно';

  @override
  String get lessonQuizTypeText => 'Текстовый ввод';

  @override
  String get lessonQuizOptionsLabel => 'Варианты (по одному на строку)';

  @override
  String get lessonQuizCorrectIndexLabel => 'Номер правильного варианта (с 1)';

  @override
  String get lessonQuizCorrectTextLabel => 'Правильный ответ';

  @override
  String get lessonQuizExplanationLabel => 'Пояснение (необязательно)';

  @override
  String get lessonAddTermButton => 'Добавить термин';

  @override
  String get lessonTermLabel => 'Термин';

  @override
  String get lessonDefinitionLabel => 'Определение';

  @override
  String get aiCourseTitle => 'Создать курс с ИИ';

  @override
  String get aiTopicLabel => 'Тема курса';

  @override
  String get aiTopicHint => 'Например: Основы Flutter BLoC';

  @override
  String get aiLanguageLabel => 'Язык курса';

  @override
  String get aiLessonsCountLabel => 'Количество уроков';

  @override
  String get aiExtraPromptLabel => 'Дополнительные пожелания (необязательно)';

  @override
  String get aiNotesLabel => 'Заметки / конспект (необязательно)';

  @override
  String aiCostNotice(int coins) {
    return 'Стоимость генерации: $coins монет';
  }

  @override
  String get aiGenerateButton => 'Сгенерировать курс';

  @override
  String get aiPreviewTitle => 'Предпросмотр курса';

  @override
  String get aiPreviewHint =>
      'Вы можете отредактировать название, описание и уроки перед сохранением.';

  @override
  String get aiSaveCourseButton => 'Сохранить курс';

  @override
  String get foldersTabMy => 'Мои папки';

  @override
  String get foldersTabPublic => 'Публичные';

  @override
  String get foldersSearchHint => 'Поиск папок…';

  @override
  String get foldersCreateFolder => 'Новая папка';

  @override
  String get foldersCreateModule => 'Новый модуль';

  @override
  String get foldersTitleLabel => 'Название папки';

  @override
  String get foldersDescriptionLabel => 'Описание';

  @override
  String get foldersSaveAction => 'Сохранить себе';

  @override
  String get foldersSavedLabel => 'Сохранено';

  @override
  String get foldersModulesSection => 'Модули в папке';

  @override
  String get foldersNoModulesYet => 'В папке пока нет модулей';

  @override
  String get moduleTitleLabel => 'Название модуля';

  @override
  String get moduleDescriptionLabel => 'Описание модуля';

  @override
  String get moduleDisplaySettings => 'Настройки показа';

  @override
  String get moduleShowTermFirst => 'Сначала термин';

  @override
  String get moduleShowDefFirst => 'Сначала перевод';

  @override
  String get moduleShuffleTerms => 'Случайный порядок';

  @override
  String get moduleAddTerm => 'Добавить слово';

  @override
  String get moduleSmartImport => 'Умный импорт';

  @override
  String get moduleTermsSection => 'Список слов';

  @override
  String get moduleNoTermsYet => 'В модуле пока нет слов';

  @override
  String get moduleTapToFlip => 'Нажмите на карточку, чтобы перевернуть';

  @override
  String get moduleFrontSide => 'Термин';

  @override
  String get moduleBackSide => 'Определение';

  @override
  String get moduleStillLearning => 'Ещё учу';

  @override
  String get moduleKnowIt => 'Знаю';

  @override
  String get moduleMatchInstruction => 'Сопоставьте термины и определения';

  @override
  String get moduleSessionFinished => 'Тренировка завершена!';

  @override
  String moduleLearnedCount(int count) {
    return 'Выучено: $count';
  }

  @override
  String moduleMistakesCount(int count) {
    return 'Ошибок: $count';
  }

  @override
  String get moduleBackToModule => 'К модулю';

  @override
  String get smartImportTitle => 'Умный импорт слов';

  @override
  String get smartImportPasteLabel => 'Вставьте текст со словами';

  @override
  String get smartImportPasteHint =>
      'Пример:\napple[niko]яблоко\nbook[niko]книга';

  @override
  String get smartImportTermDelimiter => 'Разделитель слова и перевода';

  @override
  String get smartImportCardDelimiter =>
      'Разделитель карточек (Enter по умолчанию)';

  @override
  String get smartImportReplaceSwitch => 'Заменить существующие слова';

  @override
  String smartImportPreviewCount(int count) {
    return 'Распознано карточек: $count';
  }

  @override
  String smartImportSkippedCount(int count) {
    return 'Пропущено строк: $count';
  }

  @override
  String smartImportCommitButton(int count) {
    return 'Импортировать ($count)';
  }

  @override
  String get mistakesSourceLesson => 'Из урока';

  @override
  String get mistakesSourceFlashcard => 'Из карточек';

  @override
  String mistakesEstimatedTime(int minutes, int count) {
    return '~$minutes мин · Осталось: $count';
  }

  @override
  String get mistakesCompletedTitle => 'Ошибки отработаны!';

  @override
  String mistakesResolvedCount(int count) {
    return 'Исправлено: $count';
  }

  @override
  String mistakesRemainingCount(int count) {
    return 'Осталось нерешённых: $count';
  }

  @override
  String get profileEditTitle => 'Редактировать профиль';

  @override
  String get profileDisplayNameLabel => 'Отображаемое имя';

  @override
  String get profileBioLabel => 'О себе';

  @override
  String get profileAvatarUrlLabel => 'URL аватарки';

  @override
  String get profileStreakTitle => 'Стрик';

  @override
  String profileStreakDays(int days) {
    return '$days дн.';
  }

  @override
  String profileLongestStreak(int days) {
    return 'Рекорд: $days дн.';
  }

  @override
  String get profileBalanceTitle => 'Баланс';

  @override
  String get profileGetCoinsButton => 'Получить валюту';

  @override
  String get profileHeatmapTitle => 'Активность';

  @override
  String get profileHeatmapLess => 'Меньше';

  @override
  String get profileHeatmapMore => 'Больше';

  @override
  String profileHeatmapDayDetails(String date, int lessons, int cards, int xp) {
    return '$date: уроков $lessons, карточек $cards, +$xp XP';
  }

  @override
  String get profileStatsTitle => 'Статистика';

  @override
  String get profileStatStudyDays => 'Дней учёбы';

  @override
  String get profileStatLessons => 'Уроков';

  @override
  String get profileStatCards => 'Карточек';

  @override
  String get profileStatMistakesFixed => 'Исправлено ошибок';

  @override
  String get profileStatMinutes => 'Минут';

  @override
  String get profileCreatedCoursesTitle => 'Созданные курсы';

  @override
  String get profileEnrolledCoursesTitle => 'Изучаемые курсы';

  @override
  String get profileNoCoursesYet => 'Пока пусто';

  @override
  String get walletTitle => 'Игровая валюта';

  @override
  String get walletCurrentBalance => 'Текущий баланс';

  @override
  String get walletSimulatedNote =>
      'Тестовая покупка без реального списания средств (MVP).';

  @override
  String get walletPackSmall => 'Стартовый пакет (+100)';

  @override
  String get walletPackMedium => 'Оптимальный пакет (+300)';

  @override
  String get walletPackLarge => 'Максимум (+1000)';

  @override
  String get walletTransactionsTitle => 'История операций';

  @override
  String get walletNoTransactions => 'Операций пока нет';

  @override
  String walletPurchasedSuccess(int coins) {
    return 'Начислено +$coins монет';
  }

  @override
  String get settingsAppearanceSection => 'Оформление';

  @override
  String get settingsThemeSystem => 'Системная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsLanguageSection => 'Язык интерфейса';

  @override
  String get settingsRemindersSection => 'Напоминания об учёбе';

  @override
  String get settingsRemindersToggle => 'Ежедневное напоминание';

  @override
  String get settingsReminderTimeLabel => 'Время напоминания';

  @override
  String get settingsAccountSection => 'Аккаунт';

  @override
  String get settingsBindEmailButton => 'Привязать почту';

  @override
  String settingsEmailBound(String email) {
    return 'Почта: $email';
  }

  @override
  String get settingsLogoutButton => 'Выйти из аккаунта';

  @override
  String get settingsOfflineSection => 'Офлайн-доступ';

  @override
  String get settingsOfflineDownloadToggle => 'Скачивание курсов (офлайн)';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingStartButton => 'Начать';

  @override
  String get onboardingSlide1Title => 'Преврати обучение в привычку';

  @override
  String get onboardingSlide1Subtitle =>
      'Короткие 5-минутные занятия без длинных лекций и перегрузки.';

  @override
  String get onboardingSlide2Title => 'Карточки и умные термины';

  @override
  String get onboardingSlide2Subtitle =>
      'Сохраняйте термины из уроков в карточки, учите в 4 режимах и исправляйте ошибки за 2 минуты.';

  @override
  String get onboardingSlide3Title => 'ИИ-ассистент и серия дней';

  @override
  String get onboardingSlide3Subtitle =>
      'Создавайте курсы на любую тему с помощью ИИ и отслеживайте прогресс на тепловой карте.';

  @override
  String get authLoginOrEmailLabel => 'Логин или почта';

  @override
  String get authConfirmPasswordLabel => 'Повторите пароль';

  @override
  String get authPasswordsDoNotMatch => 'Пароли не совпадают';

  @override
  String get authUsernameInvalidFormat =>
      'Только латинские буквы, цифры, точка, дефис или _';

  @override
  String get authOrDivider => 'или';

  @override
  String get authContinueAsGuest => 'Войти как гость';

  @override
  String get authNoAccountPrompt => 'Нет аккаунта?';

  @override
  String get authHaveAccountPrompt => 'Уже есть аккаунт?';

  @override
  String get authSwitchToRegister => 'Зарегистрироваться';

  @override
  String get authSwitchToLogin => 'Войти';

  @override
  String get authGuestBadge => 'Гостевой режим';

  @override
  String get mediaPickGalleryOrFile => 'Выбрать фото с устройства';

  @override
  String get mediaPickCamera => 'Сделать фото';

  @override
  String get mediaEnterUrlAction => 'Указать ссылку (URL)';

  @override
  String get mediaUploading => 'Загрузка изображения…';

  @override
  String get mediaUploadSuccess => 'Изображение загружено';

  @override
  String get mediaRemoveImage => 'Удалить изображение';

  @override
  String get walletConditionalDisclaimer =>
      'Цены условные. Это внутренняя валюта, реальные деньги не списываются.';

  @override
  String homeGreeting(String name) {
    return 'Привет, $name!';
  }

  @override
  String get homeGreetingSubtitle => '5 минут в день, и тема освоена';

  @override
  String get homeNotificationsTooltip => 'Напоминания об учёбе';

  @override
  String get homeRemindersDisabledNote => 'Ежедневные напоминания выключены';

  @override
  String get homeOpenSettingsAction => 'Открыть настройки';

  @override
  String get continueLearningFull => 'Продолжить обучение';

  @override
  String get quickActionContinue => 'Продолжить';

  @override
  String get quickActionCreateAi => 'Создать с ИИ';

  @override
  String get quickActionCreateCourse => 'Создать курс';

  @override
  String get quickActionImportWords => 'Импорт слов';

  @override
  String get quickActionNoContinueCourse =>
      'Откройте любой курс из каталога, чтобы начать';

  @override
  String get quickImportDialogTitle => 'Быстрый импорт слов';

  @override
  String get quickImportStartAction => 'Импортировать';

  @override
  String get quickImportOpenFolders => 'Открыть папки';

  @override
  String get categoryAll => 'Все';

  @override
  String get categoryProgramming => 'Программирование';

  @override
  String get categoryLanguages => 'Языки';

  @override
  String get categoryDesign => 'Дизайн';

  @override
  String get categoryBusiness => 'Бизнес';

  @override
  String get categoryScience => 'Наука';

  @override
  String get coursesFilterBookmarked => 'Закладки';

  @override
  String get coursesResetFilters => 'Сбросить фильтры';

  @override
  String get coursesLoadMore => 'Загрузить ещё';

  @override
  String get coursesBookmarkAdd => 'Добавить в закладки';

  @override
  String get coursesBookmarkRemove => 'Убрать из закладок';

  @override
  String get coursesBookmarkedSuccess => 'Курс добавлен в закладки';

  @override
  String get coursesUnbookmarkedSuccess => 'Курс удалён из закладок';

  @override
  String get walletTopUpBannerTitle => 'Пополнить баланс';

  @override
  String get walletTopUpButton => 'Пополнить';

  @override
  String get courseShareAction => 'Поделиться';

  @override
  String get courseShareSheetTitle => 'Поделиться курсом';

  @override
  String get courseShareCopyButton => 'Скопировать описание';

  @override
  String get courseShareCopied => 'Описание курса скопировано';

  @override
  String get courseProgressTitle => 'Прогресс курса';

  @override
  String courseProgressLessonsRatio(int completed, int total) {
    return '$completed из $total уроков';
  }

  @override
  String get courseTabAbout => 'О курсе';

  @override
  String get courseTabLessons => 'Занятия';

  @override
  String get courseTabReviews => 'Отзывы';

  @override
  String get courseStartButton => 'Начать курс';

  @override
  String get courseContinueButton => 'Продолжить курс';

  @override
  String get courseAboutDescriptionTitle => 'Описание курса';

  @override
  String get courseAboutNoDescription =>
      'Автор пока не добавил подробное описание.';

  @override
  String get courseAboutTagsTitle => 'Теги';

  @override
  String get courseAboutDetailsTitle => 'О программе';

  @override
  String courseEnrolledStudents(int count) {
    return '$count уч.';
  }

  @override
  String get courseOtherLessonsModule => 'Дополнительные занятия';

  @override
  String get lessonTypeTheory => 'Теория';

  @override
  String get lessonTypePractice => 'Практика';

  @override
  String get lessonTypeQuiz => 'Квиз';

  @override
  String get courseEnrolledSuccess => 'Вы успешно записались на курс!';

  @override
  String get courseOfflineSavedSuccess => 'Курс сохранён для работы оффлайн';

  @override
  String get courseOfflineRemovedSuccess => 'Курс удалён из оффлайн-памяти';

  @override
  String get courseReviewSubmittedSuccess => 'Отзыв опубликован!';

  @override
  String get courseReviewDeletedSuccess => 'Ваш отзыв удалён';

  @override
  String lessonStepProgress(int current, int total) {
    return 'Занятие $current из $total';
  }

  @override
  String get lessonEmptyContentTitle => 'В этом уроке пока нет материалов';

  @override
  String get lessonExamplesTitle => 'Примеры';

  @override
  String get lessonExampleDefaultTitle => 'Пример';

  @override
  String get lessonCopyCodeTooltip => 'Копировать код';

  @override
  String get lessonCodeCopied => 'Код скопирован';

  @override
  String get lessonMatchingTitle => 'Сопоставление пар';

  @override
  String get lessonMatchingInstruction =>
      'Соотнесите каждый термин с его определением';

  @override
  String get lessonMatchingWrongFeedback => 'Некоторые пары соединены неверно';

  @override
  String get lessonQuizTypeMatching => 'Сопоставление пар';

  @override
  String get lessonQuizTypeSelfCheck => 'Свободный ответ (самопроверка)';

  @override
  String get lessonSelfCheckHint => 'Напишите ответ своими словами…';

  @override
  String get lessonShowReferenceAnswer => 'Показать эталонный ответ';

  @override
  String get lessonReferenceAnswerLabel => 'Эталонный ответ';

  @override
  String get lessonYourAnswerLabel => 'Ваш ответ';

  @override
  String get lessonSelfCheckPrompt => 'Сравните свой ответ с эталоном:';

  @override
  String get lessonSelfCheckCorrectBtn => 'Я ответил верно';

  @override
  String get lessonSelfCheckWrongBtn => 'Была ошибка';

  @override
  String get courseCompletedTitle => 'Курс завершён!';

  @override
  String courseCompletedSubtitle(String title) {
    return 'Отличная работа! Вы прошли курс «$title»';
  }

  @override
  String get lessonAccuracyLabel => 'Точность';

  @override
  String lessonCorrectAnswersCount(int score, int maxScore) {
    return '$score из $maxScore';
  }

  @override
  String get lessonCorrectAnswersSubtitle => 'Верных ответов';

  @override
  String get lessonTheoryCompletedLabel => 'Теория изучена';

  @override
  String get lessonTimeSpentSubtitle => 'Время прохождения';

  @override
  String get lessonYourRewardTitle => 'Ваша награда';

  @override
  String lessonCoinsTengeEarned(int coins) {
    return '+$coins ₸';
  }

  @override
  String lessonStreakBonusLabel(int coins) {
    return 'Бонус серии +$coins ₸';
  }

  @override
  String get lessonRepeatNoCoinsNote => 'Повтор урока';

  @override
  String get lessonLevelUpBadge => 'Новый уровень!';

  @override
  String lessonUnlockedBadgeLabel(String title) {
    return 'Значок «$title»';
  }

  @override
  String get lessonStatsSectionTitle => 'Статистика';

  @override
  String get lessonCurrentStreakLabel => 'Текущая серия';

  @override
  String get lessonCourseProgressLabel => 'Прогресс курса';

  @override
  String get lessonNextLessonButton => 'Следующий урок';

  @override
  String get lessonToCourseButton => 'К курсу';

  @override
  String lessonPracticeMistakesButton(int count) {
    return 'Работа над ошибками ($count)';
  }

  @override
  String mistakesPreviousAnswerLabel(String answer) {
    return 'Ваш прошлый ответ: $answer';
  }

  @override
  String mistakesRepeatCountBadge(int count) {
    return '×$count';
  }

  @override
  String get categoryGeneral => 'Общее';

  @override
  String get aiGenHeroSubtitle =>
      'Опишите тему: ИИ соберёт микро-курс с теорией, примерами и заданиями';

  @override
  String get aiGenGoalsLabel => 'Цели обучения';

  @override
  String get aiGenGoalsMultiHint => 'Можно несколько';

  @override
  String get aiGoalUnderstandTopic => 'Разобраться в теме';

  @override
  String get aiGoalPractice => 'Больше практики';

  @override
  String get aiGoalExamPrep => 'Подготовка к экзамену';

  @override
  String get aiGoalVocabulary => 'Термины и словарь';

  @override
  String get aiGenDurationLabel => 'Длительность';

  @override
  String get aiGenFormatLabel => 'Формат';

  @override
  String aiGenFormatValue(int count) {
    return '$count мини-уроков + тесты';
  }

  @override
  String get aiGenExtraSection => 'Дополнительные настройки и файл';

  @override
  String get aiGenAttachFile => 'Прикрепить конспект (.txt, .md, .csv)';

  @override
  String get aiGenCostLabel => 'Стоимость генерации';

  @override
  String get aiGenBalanceLabel => 'Ваш баланс';

  @override
  String aiGenInsufficientCoins(int cost, int balance) {
    return 'Недостаточно монет: нужно ₸$cost, на балансе ₸$balance';
  }

  @override
  String get aiGenTopUpAction => 'Пополнить';

  @override
  String get aiGenPrivateNote =>
      'Курс сохранится как личный, опубликовать его можно позже';

  @override
  String get aiGenStepAnalyze => 'Анализируем тему';

  @override
  String get aiGenStepStructure => 'Подбираем структуру курса';

  @override
  String get aiGenStepMaterials => 'Создаём материалы и примеры';

  @override
  String get aiGenStepQuiz => 'Готовим задания и мини-тест';

  @override
  String get aiGenGeneratingTitle => 'Создаём ваш курс…';

  @override
  String get aiGenGeneratingSubtitle => 'Обычно это занимает 15–40 секунд';

  @override
  String get aiGenErrorTitle => 'Не удалось создать курс';

  @override
  String get aiGenSaveErrorHint =>
      'Курс сгенерирован, но не удалось сохранить его на сервере. Попробуйте сохранить ещё раз.';

  @override
  String get builderTitle => 'Конструктор курса';

  @override
  String get builderDefaultModuleTitle => 'Основной модуль';

  @override
  String get builderUntitledCourse => 'Новый курс без названия';

  @override
  String get builderTabStructure => 'Структура';

  @override
  String get builderTabSettings => 'Настройки';

  @override
  String get builderTabPreview => 'Превью';

  @override
  String get builderSaveDraft => 'Черновик';

  @override
  String get builderPublish => 'Опубликовать';

  @override
  String get builderSaveChanges => 'Сохранить';

  @override
  String get builderDraftSaved => 'Черновик курса сохранён';

  @override
  String get builderChangesSaved => 'Изменения курса сохранены';

  @override
  String get builderPublished => 'Курс опубликован!';

  @override
  String get builderErrTitleTooShort =>
      'Введите название курса (минимум 2 символа)';

  @override
  String get builderErrNoLessons =>
      'Добавьте хотя бы один урок перед публикацией';

  @override
  String get builderErrSave => 'Не удалось сохранить курс';

  @override
  String get builderModuleNameLabel => 'Название модуля';

  @override
  String get builderAddModule => 'Добавить модуль';

  @override
  String builderNewModuleDefault(int number) {
    return 'Модуль $number';
  }

  @override
  String get builderModuleRename => 'Переименовать модуль';

  @override
  String get builderMoveUp => 'Переместить выше';

  @override
  String get builderMoveDown => 'Переместить ниже';

  @override
  String builderDeleteModuleConfirm(String title) {
    return 'Удалить модуль «$title» вместе со всеми его уроками?';
  }

  @override
  String builderDeleteLessonConfirm(String title) {
    return 'Удалить урок «$title»?';
  }

  @override
  String get builderLessonMoveTo => 'Перенести в модуль';

  @override
  String get builderDiscardTitle => 'Выйти без сохранения?';

  @override
  String get builderDiscardMessage =>
      'Несохранённые изменения в курсе будут потеряны.';

  @override
  String get builderDiscardConfirm => 'Выйти';

  @override
  String get builderKeepEditing => 'Остаться';

  @override
  String get builderEmptyTitle => 'Пока нет модулей';

  @override
  String get builderEmptySubtitle =>
      'Создайте первый модуль и добавьте в него микро-уроки';

  @override
  String get builderModulesTitle => 'Программа курса';

  @override
  String get builderModuleNoLessons => 'В этом модуле пока нет уроков';

  @override
  String get builderCoverLabel => 'Обложка курса';

  @override
  String get builderPublicHint =>
      'Курс будет виден другим пользователям в каталоге';

  @override
  String get builderStatusDraft => 'Черновик';

  @override
  String get builderStatusPublished => 'Опубликован';

  @override
  String get lessonBlockExample => 'Пример кода / разбор';

  @override
  String get lessonBlockKeyTerm => 'Ключевой термин';

  @override
  String get lessonExampleTitleLabel => 'Заголовок примера';

  @override
  String get lessonExampleLanguageLabel => 'Язык (например, python, dart)';

  @override
  String get lessonExampleCodeLabel => 'Код или фрагмент';

  @override
  String get lessonExampleExplanationLabel => 'Пояснение';

  @override
  String lessonBlockOptionsCount(int count) {
    return '$count вар.';
  }

  @override
  String lessonBlockPairsCount(int count) {
    return '$count пар';
  }

  @override
  String get lessonEditorTypeLabel => 'Тип урока';

  @override
  String get lessonEditorContentTitle => 'Теория (Markdown)';

  @override
  String get lessonToolbarCode => 'Блок кода';

  @override
  String get lessonToolbarList => 'Список';

  @override
  String get lessonEditorTheoryHint =>
      'Кратко объясните тему урока (на 3–5 минут чтения)…';

  @override
  String get lessonEditorImagesTitle => 'Иллюстрации';

  @override
  String get lessonEditorBlocksTitle => 'Задания, примеры и термины';

  @override
  String get lessonEditorNoBlocks =>
      'Добавьте тесты, пары, свободный ответ, примеры или термины';

  @override
  String get lessonEditorAddBlock => 'Добавить блок';

  @override
  String get lessonEditorSaveLesson => 'Сохранить урок';

  @override
  String get taskEditorTitle => 'Редактор задания';

  @override
  String get taskTypeQuiz => 'Квиз';

  @override
  String get taskTypeMatching => 'Соответствие';

  @override
  String get taskTypeFreeAnswer => 'Свободный ответ';

  @override
  String get taskQuestionLabel => 'Текст вопроса';

  @override
  String get taskInstructionLabel => 'Инструкция задания';

  @override
  String get taskMultipleCorrectSwitch => 'Несколько правильных ответов';

  @override
  String get taskMarkCorrectTooltip => 'Отметить правильным';

  @override
  String taskOptionLabel(int number) {
    return 'Вариант $number';
  }

  @override
  String get taskAddOption => 'Добавить вариант';

  @override
  String get taskPairLeftLabel => 'Слева (термин)';

  @override
  String get taskPairRightLabel => 'Справа (пара)';

  @override
  String get taskAddPair => 'Добавить пару';

  @override
  String get taskReferenceLabel => 'Эталонный ответ';

  @override
  String get taskAutoCheckSwitch => 'Автопроверка точного совпадения';

  @override
  String get taskAutoCheckHint =>
      'Без этого ученик сравнивает ответ сам (самопроверка)';

  @override
  String get taskErrQuestion => 'Введите текст вопроса (минимум 2 символа)';

  @override
  String get taskErrOptions => 'Заполните минимум 2 варианта ответа';

  @override
  String get taskErrCorrect => 'Отметьте хотя бы один правильный вариант';

  @override
  String get taskErrPairs => 'Заполните минимум 2 пары для сопоставления';

  @override
  String get taskErrReference => 'Введите эталонный ответ';

  @override
  String get quizletHubTitle => 'Карточки и папки';

  @override
  String get quizletFilterAll => 'Все';

  @override
  String get quizletFilterDecks => 'Колоды';

  @override
  String get quizletFilterFolders => 'Папки';

  @override
  String get quizletDecksSection => 'Колоды карточек';

  @override
  String get quizletFoldersSection => 'Папки';

  @override
  String get quizletSearchHint => 'Поиск колод и папок…';

  @override
  String get quizletCreateDeckManual => 'Создать колоду';

  @override
  String get quizletCreateDeckImport => 'Умный импорт';

  @override
  String get quizletCreateFolderAction => 'Новая папка';

  @override
  String get quizletEmptyTitle => 'Колод и папок пока нет';

  @override
  String get quizletEmptySubtitle =>
      'Создайте колоду вручную, импортируйте список слов или соберите папку';

  @override
  String quizletDeleteDeckConfirm(String title) {
    return 'Удалить колоду «$title» со всеми карточками?';
  }

  @override
  String quizletDeleteFolderConfirm(String title) {
    return 'Удалить папку «$title»?';
  }

  @override
  String get quizletFolderColorLabel => 'Цвет папки';

  @override
  String get quizletFolderIconLabel => 'Иконка';

  @override
  String get quizletEditFolderTitle => 'Редактировать папку';

  @override
  String get moduleEditDeckAction => 'Редактировать колоду';

  @override
  String get moduleDeleteDeckAction => 'Удалить колоду';

  @override
  String get moduleEditTermTitle => 'Редактировать карточку';

  @override
  String moduleDeleteTermConfirm(String term) {
    return 'Удалить карточку «$term»?';
  }

  @override
  String get moduleSearchTermsHint => 'Поиск по терминам…';

  @override
  String get moduleFilterAllMastery => 'Все статусы';

  @override
  String get moduleTermImageLabel => 'Изображение карточки (необязательно)';

  @override
  String get moduleModeFlashcardsSubtitle => 'Повторение терминов';

  @override
  String get moduleModeLearnSubtitle => 'Адаптивный режим';

  @override
  String get moduleModeMatchSubtitle => 'Соотнеси термины и значения';

  @override
  String get moduleModeTestSubtitle => 'Проверь свои знания';

  @override
  String get moduleOfflineCachedBadge => 'Из кэша';

  @override
  String get deckBuilderCreateTitle => 'Новая колода';

  @override
  String get deckBuilderEditTitle => 'Конструктор колоды';

  @override
  String get deckBuilderFolderLabel => 'Папка (необязательно)';

  @override
  String get deckBuilderNoFolder => 'Без папки';

  @override
  String deckBuilderCardsSection(int count) {
    return 'Карточки ($count)';
  }

  @override
  String deckBuilderCardNumber(int number) {
    return 'Карточка $number';
  }

  @override
  String get deckBuilderAddCard => 'Добавить карточку';

  @override
  String get deckBuilderSwapSides => 'Поменять местами';

  @override
  String get deckBuilderSaveCreate => 'Создать колоду';

  @override
  String get deckBuilderSaveUpdate => 'Сохранить изменения';

  @override
  String get deckBuilderErrTitleRequired => 'Введите название колоды';

  @override
  String get deckBuilderErrAtLeastOneCard =>
      'Заполните хотя бы одну карточку (термин и определение)';

  @override
  String get deckBuilderSavedSuccess => 'Колода сохранена';

  @override
  String get smartImportPickFile => 'Выбрать .txt / .csv';

  @override
  String smartImportSelectedFile(String name) {
    return 'Файл: $name';
  }

  @override
  String get smartImportCleanupSwitch => 'Умная очистка строк';

  @override
  String get smartImportCleanupHint =>
      'Убирает нумерацию, лишние пробелы и автоопределяет тире/табы';

  @override
  String get smartImportPresetsLabel => 'Быстрые разделители';

  @override
  String get smartImportPresetTab => 'Tab';

  @override
  String smartImportCreateModuleButton(int count) {
    return 'Создать колоду ($count)';
  }

  @override
  String get smartImportDeckSettingsTitle => 'Параметры новой колоды';

  @override
  String get studySwipeHint => 'Свайп влево: повторить · вправо: знаю';

  @override
  String get studyRepeatAction => 'Повторить';

  @override
  String get studySwitchToTyping => 'Ввести ответ вручную';

  @override
  String get studySwitchToOptions => 'Выбрать из вариантов';

  @override
  String get studySwapFrontBack => 'Поменять сторону карточек';

  @override
  String studyMatchPairsProgress(int matched, int total) {
    return 'Найдено пар: $matched из $total';
  }

  @override
  String studyMatchTimerLabel(int seconds) {
    return '$seconds с';
  }

  @override
  String studyTestQuestionOf(int current, int total) {
    return 'Вопрос $current из $total';
  }

  @override
  String get studyTestTrueFalsePrompt => 'Верно ли соответствие?';

  @override
  String get studyTestTrue => 'Верно';

  @override
  String get studyTestFalse => 'Неверно';

  @override
  String get studyTestSubmitButton => 'Проверить тест';

  @override
  String studyTestAnsweredProgress(int answered, int total) {
    return 'Отвечено: $answered из $total';
  }

  @override
  String get studyTestReviewMistakes => 'Ошибки в тесте';

  @override
  String studyAccuracyLabel(int percent) {
    return 'Точность: $percent%';
  }

  @override
  String get studyRestartSession => 'Пройти ещё раз';

  @override
  String studyHardTermsTitle(int count) {
    return 'Сложные термины ($count)';
  }

  @override
  String get studyOfflineQueuedNote =>
      'Сохранено офлайн, синхронизируется при подключении';

  @override
  String folderTabModules(int count) {
    return 'Модули ($count)';
  }

  @override
  String folderTabTerms(int count) {
    return 'Термины ($count)';
  }

  @override
  String get folderCreateModuleButton => 'Создать модуль';

  @override
  String get quizletCreateSheetTitle => 'Создать';

  @override
  String get studyMatchMatchedFeedback => 'Пара найдена!';

  @override
  String get studyMatchMismatchFeedback => 'Не совпадает, попробуйте ещё раз';

  @override
  String get studyStatLearnedLabel => 'Выучено';

  @override
  String get studyStatMistakesLabel => 'Ошибок';

  @override
  String get deckBuilderVisibilityHint =>
      'Колода будет видна другим пользователям';

  @override
  String profileLevelFull(int level) {
    return 'Уровень $level';
  }

  @override
  String get profileStreakSubtitle => 'Серия';

  @override
  String get profileActivityCalendarTitle => 'Календарь';

  @override
  String get profileActivityCalendarSubtitle => 'Активность';

  @override
  String get profileDetailedStatsAction => 'Подробнее';

  @override
  String get profileStatCourses => 'Курсов';

  @override
  String get profileStatStudyTime => 'В обучении';

  @override
  String get profileStatAvgScore => 'Средний балл';

  @override
  String get profileLearningStatsTitle => 'Статистика обучения';

  @override
  String get profileCompletedCoursesLabel => 'Пройдено курсов';

  @override
  String get profileMasteredWordsLabel => 'Изучено слов';

  @override
  String get profileLessonsCompletedLabel => 'Уроков завершено';

  @override
  String get profileStudyTimeLabel => 'Время обучения';

  @override
  String profileDurationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String profileDurationMinutesOnly(int minutes) {
    return '$minutes мин';
  }

  @override
  String get profileCourseProgressTitle => 'Прогресс по курсам';

  @override
  String get profileSeeAllAction => 'Смотреть все';

  @override
  String get profileShowLessAction => 'Свернуть';

  @override
  String get profileAchievementsTitle => 'Достижения';

  @override
  String get profileAllAchievementsAction => 'Все достижения';

  @override
  String profileAchievementsProgress(int unlocked, int total) {
    return '$unlocked из $total';
  }

  @override
  String get profileUpdatedSuccess => 'Профиль обновлён';

  @override
  String get profileAvatarSectionLabel => 'Фото профиля';

  @override
  String get profileGuestBannerTitle => 'Гостевой аккаунт';

  @override
  String get profileGuestBannerSubtitle =>
      'Привяжите почту, чтобы сохранить прогресс и достижения';

  @override
  String get profileGuestUpgradeAction => 'Привязать';

  @override
  String get profileQuickSettingsTitle => 'Быстрые настройки';

  @override
  String get profileAllSettingsAction => 'Все настройки';

  @override
  String get achFirstCourseTitle => 'Первый курс';

  @override
  String get achFirstCourseDesc => 'Завершите свой первый курс';

  @override
  String get achStreak7Title => 'Серия 7 дней';

  @override
  String get achStreak7Desc => 'Учитесь 7 дней подряд';

  @override
  String get achCourses5Title => '5 курсов';

  @override
  String get achCourses5Desc => 'Пройдите 5 курсов';

  @override
  String get achLessons50Title => '50 уроков';

  @override
  String get achLessons50Desc => 'Завершите 50 пятиминутных уроков';

  @override
  String get achWords1000Title => '1000 слов';

  @override
  String get achWords1000Desc => 'Выучите 1000 терминов в карточках';

  @override
  String get achMistakesFixerTitle => 'Мастер работы над ошибками';

  @override
  String get achMistakesFixerDesc => 'Исправьте 10 ошибок';

  @override
  String get activityTitle => 'Активность';

  @override
  String get activityTabCalendar => 'Календарь';

  @override
  String get activityTabStats => 'Статистика';

  @override
  String get activityCurrentStreakLabel => 'Текущая серия';

  @override
  String get activityPeriodWeek => 'За 7 дней';

  @override
  String get activityPeriodMonth => 'За 30 дней';

  @override
  String get activityPeriodYear => 'За год';

  @override
  String get activityNoActivityOnDay => 'В этот день занятий не было';

  @override
  String activityDaySummary(
    String date,
    int lessons,
    int cards,
    int minutes,
    int xp,
  ) {
    return '$date · $lessons ур. · $cards карт. · $minutes мин · +$xp XP';
  }

  @override
  String get activityChartTitle => 'График активности';

  @override
  String get activityMinutesUnit => 'мин';

  @override
  String get activityWeekdayMon => 'Пн';

  @override
  String get activityWeekdayTue => 'Вт';

  @override
  String get activityWeekdayWed => 'Ср';

  @override
  String get activityWeekdayThu => 'Чт';

  @override
  String get activityWeekdayFri => 'Пт';

  @override
  String get activityWeekdaySat => 'Сб';

  @override
  String get activityWeekdaySun => 'Вс';

  @override
  String get activityMonthJan => 'Январь';

  @override
  String get activityMonthFeb => 'Февраль';

  @override
  String get activityMonthMar => 'Март';

  @override
  String get activityMonthApr => 'Апрель';

  @override
  String get activityMonthMay => 'Май';

  @override
  String get activityMonthJun => 'Июнь';

  @override
  String get activityMonthJul => 'Июль';

  @override
  String get activityMonthAug => 'Август';

  @override
  String get activityMonthSep => 'Сентябрь';

  @override
  String get activityMonthOct => 'Октябрь';

  @override
  String get activityMonthNov => 'Ноябрь';

  @override
  String get activityMonthDec => 'Декабрь';

  @override
  String get walletBuyCoinsTitle => 'Купить монеты';

  @override
  String get walletBuyCoinsSubtitle =>
      'Внутренняя валюта для генерации курсов, разблокировки модулей и других возможностей.';

  @override
  String get walletBuyAction => 'Купить';

  @override
  String get walletPopularBadge => 'Популярно';

  @override
  String walletCoinsAmount(int coins) {
    return '$coins монет';
  }

  @override
  String get walletPackSubtitle100 => 'Для старта';

  @override
  String get walletPackSubtitle300 => 'Выгодный набор';

  @override
  String get walletPackSubtitle600 => 'Больше возможностей';

  @override
  String get walletPackSubtitle1200 => 'Для активного обучения';

  @override
  String get walletPackSubtitle2500 => 'Максимальная выгода';

  @override
  String get settingsSyncSection => 'Синхронизация и кэш';

  @override
  String get settingsConnectionOnline => 'В сети';

  @override
  String get settingsConnectionOffline => 'Нет сети';

  @override
  String settingsCachedSummary(int courses, int modules) {
    return 'Курсов в кэше: $courses · Модулей: $modules';
  }

  @override
  String settingsPendingSyncCount(int count) {
    return 'Ожидают синхронизации: $count';
  }

  @override
  String get settingsAllSyncedLabel => 'Все данные синхронизированы';

  @override
  String get settingsSyncNowButton => 'Синхронизировать';

  @override
  String get settingsClearCacheButton => 'Очистить кэш';

  @override
  String get settingsClearCacheTitle => 'Очистить офлайн-кэш?';

  @override
  String get settingsClearCacheMessage =>
      'Скачанные курсы и кэш карточек будут удалены с устройства. Неотправленные результаты сохранятся.';

  @override
  String get settingsCacheClearedSuccess => 'Офлайн-кэш очищен';

  @override
  String get settingsSyncCompletedSuccess => 'Синхронизация завершена';

  @override
  String get settingsAboutTitle => 'О приложении';

  @override
  String get settingsAboutDescription =>
      'MicroStep: приложение для микрообучения с 5-минутными уроками, ИИ-курсами и карточками терминов.';

  @override
  String settingsVersionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get logoutConfirmMessage =>
      'Локальная сессия и офлайн-кэш на этом устройстве будут очищены.';

  @override
  String get logoutConfirmButton => 'Выйти';

  @override
  String get settingsGuestUpgradeTitle => 'Сохранить гостевой аккаунт';

  @override
  String get settingsGuestUpgradeSubtitle =>
      'Укажите почту и данные для входа, чтобы перенести прогресс в постоянный аккаунт.';

  @override
  String get settingsEmailBoundSuccess => 'Почта успешно привязана';

  @override
  String get authLoginHeading => 'Войти в аккаунт';

  @override
  String get authLoginSubtitle =>
      'Продолжай обучение и отслеживай свой прогресс';

  @override
  String get authRegisterHeading => 'Создать аккаунт';

  @override
  String get authRegisterSubtitle =>
      'Присоединяйся и начни учиться уже сегодня';

  @override
  String get authInvalidEmailFormat => 'Введите корректный адрес почты';

  @override
  String get authPasswordResetHint =>
      'Введите email для получения кода восстановления, затем задайте новый пароль.';

  @override
  String get authTermsNotice =>
      'Создавая аккаунт, вы принимаете условия использования MicroStep.';

  @override
  String get studyOverrideCorrectAction => 'Я ответил правильно';

  @override
  String get navHome => 'Главная';

  @override
  String get navCards => 'Карточки';

  @override
  String get homeDailySummaryTitle => 'Сводка дня';

  @override
  String get homeActivityChartHint => 'Нажмите для подробной статистики';

  @override
  String get homeRecommendedCoursesTitle => 'Курсы для вас';

  @override
  String get homeAllCoursesAction => 'Все курсы';

  @override
  String get homeContinueEmptyTitle => 'Начните 5-минутный урок';

  @override
  String get homeContinueEmptySubtitle =>
      'Выберите курс из каталога или создайте свой с ИИ';

  @override
  String homeXpTotalLabel(int xp) {
    return '$xp XP';
  }

  @override
  String get coursesSegmentAll => 'Все';

  @override
  String get coursesSegmentMine => 'Мои';

  @override
  String get coursesSegmentBookmarked => 'Закладки';

  @override
  String get coursesCreateSheetTitle => 'Создать курс';

  @override
  String get onboardingModesBadge => '4 режима';

  @override
  String get settingsAddReminder => 'Добавить напоминание';

  @override
  String get settingsReminderDuplicate => 'Напоминание на это время уже есть';

  @override
  String get homeCoursesEmptyTitle => 'Курсов пока нет';

  @override
  String get homeCoursesEmptySubtitle => 'Здесь появятся ваши курсы';

  @override
  String get authTagline => 'Учитесь по 5 минут в день';

  @override
  String get authGuestHint =>
      'В гостевом режиме можно смотреть каталог, но нельзя проходить курсы';

  @override
  String get guestModeTitle => 'Гостевой режим';

  @override
  String get guestBannerHomeTitle => 'Войдите, чтобы начать обучение';

  @override
  String get guestBannerHomeSubtitle =>
      'Сохраняйте прогресс, серию дней и получайте награды';

  @override
  String get guestCourseBlockedNotice =>
      'В гостевом режиме нельзя проходить курсы';

  @override
  String get guestSignInToStart => 'Войти, чтобы начать';

  @override
  String get guestSignInToSaveProgress => 'Войдите, чтобы сохранять прогресс';

  @override
  String get guestProfileDescription =>
      'Войдите в аккаунт, чтобы сохранять прогресс, серию дней, XP и монеты ₸';

  @override
  String get guestSettingsDescription =>
      'Войдите в аккаунт, чтобы проходить курсы и сохранять прогресс в облаке';

  @override
  String get guestAvailableAfterLogin => 'Доступно после входа';

  @override
  String get guestAuthPromptTitle => 'Требуется вход в аккаунт';

  @override
  String get guestAuthPromptBody =>
      'Войдите или зарегистрируйтесь, чтобы проходить курсы, сохранять прогресс и создавать материалы.';

  @override
  String get coursesCreateButtonShort => 'Создать';

  @override
  String get foldersCreateButtonShort => 'Папка';

  @override
  String get foldersTabExplore => 'Обзор';

  @override
  String foldersMistakesBanner(int count) {
    return 'Работа над ошибками • $count терминов';
  }

  @override
  String get moduleWordsImportAction => 'Слова / Импорт';

  @override
  String get moduleStudyAction => 'Учить модуль';

  @override
  String moduleAllWordsCount(int count) {
    return 'Все слова ($count)';
  }

  @override
  String moduleFavoritesCount(int count) {
    return '★ Избранные ($count)';
  }

  @override
  String get mistakesRepeatRemaining => 'Повторить оставшиеся';

  @override
  String get settingsLearningSection => 'Обучение';

  @override
  String get settingsThemeRowLabel => 'Тема';

  @override
  String get settingsThemeAutoShort => 'Авто';

  @override
  String get settingsLanguageRowLabel => 'Язык';

  @override
  String profileXpToNextLevel(int xp, int level) {
    return 'Ещё $xp XP до уровня $level';
  }

  @override
  String courseBuyAndStart(int coins) {
    return 'Купить за $coins ₸';
  }

  @override
  String get battlesTitle => 'Битвы';

  @override
  String get homeBattlesSubtitle => 'Онлайн-викторины с живыми игроками';

  @override
  String get battleJoinByCodeButton => 'Войти по коду';

  @override
  String get battleJoinByCodeTitle => 'Вход по коду комнаты';

  @override
  String get battleJoinRoomAction => 'Войти в комнату';

  @override
  String get battleRoomCodeLabel => 'Код комнаты';

  @override
  String get battleRoomCodeHint => '4 цифры';

  @override
  String get battleRefreshTooltip => 'Обновить список';

  @override
  String get battleTabOpenRooms => 'Открытые комнаты';

  @override
  String get battleTabPublic => 'Публичные';

  @override
  String get battleTabMine => 'Мои';

  @override
  String get battleCreateBattlefieldAction => 'Создать поле';

  @override
  String get battleOpenRoomsEmptyTitle => 'Открытых комнат пока нет';

  @override
  String get battleOpenRoomsEmptySubtitle =>
      'Обновите список позже или создайте свою комнату из макета';

  @override
  String get battlePublicEmptyTitle => 'Публичных полей битвы пока нет';

  @override
  String get battlePublicEmptySubtitle =>
      'Создайте первое поле битвы и откройте его другим игрокам';

  @override
  String get battleMineEmptyTitle => 'У вас пока нет полей битвы';

  @override
  String get battleMineEmptySubtitle =>
      'Создайте макет с вопросами вручную или с помощью ИИ';

  @override
  String battleHostLabel(String host) {
    return 'Хост: $host';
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
    return '$count вопр.';
  }

  @override
  String battleSecondsShort(int seconds) {
    return '$seconds с';
  }

  @override
  String get battleScoringSpeed => 'Скорость';

  @override
  String get battleScoringFixed => 'Фикс';

  @override
  String get battleVisibilityPublic => 'Публичная';

  @override
  String get battleVisibilityCode => 'По коду';

  @override
  String get battleDifficultyMixed => 'Смешанная';

  @override
  String get battleDifficultyEasy => 'Лёгкий';

  @override
  String get battleDifficultyMedium => 'Средний';

  @override
  String get battleDifficultyHard => 'Сложный';

  @override
  String get battleOfflineTitle => 'Требуется подключение к интернету';

  @override
  String get battleOfflineSubtitle =>
      'Онлайн-битвы проходят только с живыми игроками в реальном времени.';

  @override
  String get battlefieldDetailTitle => 'Поле битвы';

  @override
  String get battlePublicRoomToggle => 'Публичная комната';

  @override
  String get battlePublicRoomHintOn =>
      'Комната появится в списке открытых комнат';

  @override
  String get battlePublicRoomHintOff => 'Вход только по 4-значному коду';

  @override
  String get battleCreateRoomButton => 'Создать комнату';

  @override
  String battleDetailMetaLine(
    int questions,
    int answerSec,
    int pickSec,
    String scoring,
  ) {
    return '$questions вопр. · ответ $answerSec с · выбор $pickSec с · $scoring';
  }

  @override
  String battleDetailMaxQuestions(int maxQuestions) {
    return 'раундов до $maxQuestions';
  }

  @override
  String get battleDeleteConfirmTitle => 'Удалить поле битвы?';

  @override
  String get battleDeleteConfirmMessage =>
      'Макет и его вопросы будут удалены без возможности восстановления.';

  @override
  String get battleDeletedSuccess => 'Поле битвы удалено';

  @override
  String get battleMoreActionsTooltip => 'Действия';

  @override
  String get battleEditorCreateTitle => 'Новое поле битвы';

  @override
  String get battleEditorEditTitle => 'Редактировать поле';

  @override
  String get battleEditorTitleLabel => 'Название поля битвы';

  @override
  String get battleEditorTitleHint => 'Например: Основы SQL';

  @override
  String get battleEditorDescriptionLabel => 'Описание (необязательно)';

  @override
  String get battleEditorSettingsTitle => 'Настройки матча';

  @override
  String get battleEditorAnswerTimeLabel => 'Время на ответ';

  @override
  String get battleEditorPickTimeLabel => 'Время на выбор вопроса';

  @override
  String get battleEditorScoringLabel => 'Подсчёт очков';

  @override
  String get battleEditorVisibilityLabel => 'Видимость макета';

  @override
  String get battleEditorMaxQuestionsLabel =>
      'Макс. вопросов в матче (необязательно)';

  @override
  String get battleEditorMaxQuestionsHint =>
      'Оставьте пустым для всех вопросов (3..100)';

  @override
  String battleEditorQuestionsHeader(int count) {
    return 'Вопросы ($count)';
  }

  @override
  String battleEditorQuestionNumber(int number) {
    return 'Вопрос $number';
  }

  @override
  String get battleEditorQuestionTextLabel => 'Текст вопроса';

  @override
  String get battleEditorPickerLabel => 'Метка карточки (необязательно)';

  @override
  String get battleEditorPickerLabelHint =>
      'Короткая подсказка темы без спойлера';

  @override
  String battleEditorOptionLabel(int number) {
    return 'Вариант $number';
  }

  @override
  String get battleEditorMarkCorrectTooltip => 'Отметить как верный ответ';

  @override
  String get battleEditorRemoveOptionTooltip => 'Удалить вариант';

  @override
  String get battleEditorRemoveQuestionTooltip => 'Удалить вопрос';

  @override
  String get battleEditorAddOption => 'Добавить вариант';

  @override
  String get battleEditorAddQuestion => 'Добавить вопрос';

  @override
  String get battleEditorCreateSubmit => 'Создать поле';

  @override
  String get battleEditorSaveSubmit => 'Сохранить изменения';

  @override
  String get battleEditorSavedSuccess => 'Поле битвы сохранено';

  @override
  String battleCounterCharsWords(
    int chars,
    int maxChars,
    int words,
    int maxWords,
  ) {
    return '$chars/$maxChars симв. · $words/$maxWords слов';
  }

  @override
  String get battleAiGenerateButton => 'Сгенерировать с ИИ';

  @override
  String get battleAiSheetTitle => 'ИИ-генерация вопросов';

  @override
  String battleAiBalanceLabel(int balance) {
    return 'Баланс: $balance';
  }

  @override
  String get battleAiTopicLabel => 'Тема вопросов';

  @override
  String get battleAiTopicHint => 'Минимум 3 символа';

  @override
  String get battleAiDescLabel => 'Уточнение (необязательно)';

  @override
  String battleAiQuestionCountLabel(int count) {
    return 'Количество вопросов: $count';
  }

  @override
  String get battleAiOptionsCountLabel => 'Вариантов на вопрос';

  @override
  String get battleAiDifficultyLabel => 'Сложность';

  @override
  String battleAiConfirmButton(int cost) {
    return 'Сгенерировать · $cost';
  }

  @override
  String get battleAiGeneratingLabel => 'Генерация...';

  @override
  String battleAiQuestionsAdded(int count) {
    return 'Добавлено вопросов: $count';
  }

  @override
  String get battleConnectingLabel => 'Подключение к комнате...';

  @override
  String get battleTapToCopyCode => 'Нажмите, чтобы скопировать код';

  @override
  String get battleCodeCopied => 'Код комнаты скопирован';

  @override
  String battleTtlRemaining(int minutes) {
    return 'осталось $minutes мин';
  }

  @override
  String battleParticipantsHeader(int current, int max) {
    return 'Участники ($current / $max)';
  }

  @override
  String get battleYouLabel => 'Вы';

  @override
  String get battleHostBadge => 'Хост';

  @override
  String get battleStartMatchButton => 'Начать игру';

  @override
  String get battleNeedTwoPlayersHint => 'Для старта нужно минимум 2 игрока';

  @override
  String get battleWaitingForHost => 'Ожидание старта от хоста';

  @override
  String get battleGetReadyLabel => 'Приготовьтесь';

  @override
  String battleTotalRoundsLabel(int total) {
    return 'Раундов: $total';
  }

  @override
  String battleRoundProgress(int current, int total) {
    return 'Вопрос $current из $total';
  }

  @override
  String battleAnsweredProgress(int answered, int total) {
    return 'Ответили $answered/$total';
  }

  @override
  String battleScoreCompact(int score) {
    return '$score очк.';
  }

  @override
  String battleRoundPointsEarned(int points) {
    return 'Верно! +$points очк.';
  }

  @override
  String get battleRoundWrongAnswer => 'Неверный ответ';

  @override
  String get battleRoundNoAnswer => 'Время вышло';

  @override
  String get battlePickNextTitle => 'Выберите следующий вопрос';

  @override
  String battleCardNumber(int number) {
    return 'Вопрос #$number';
  }

  @override
  String battleOtherPlayerPicking(String name) {
    return 'Игрок $name выбирает следующий вопрос';
  }

  @override
  String get battleMatchFinishedTitle => 'Итоги битвы';

  @override
  String battleWinnerLabel(String names) {
    return 'Победитель: $names';
  }

  @override
  String battleCorrectCount(int correct, int total) {
    return 'Верно: $correct из $total';
  }

  @override
  String get battleRematchButton => 'Реванш';

  @override
  String get battleExitButton => 'Выйти';

  @override
  String get battleWaitingForRematchHint => 'Хост может запустить реванш';

  @override
  String get battleLeaveMatchTitle => 'Покинуть матч?';

  @override
  String get battleLeaveMatchMessage =>
      'Если выйти сейчас, матч завершится для всех участников.';

  @override
  String get battleLeaveConfirmButton => 'Выйти из матча';

  @override
  String battleMatchCancelledPlayerLeft(String name) {
    return 'Матч отменён: игрок $name покинул комнату';
  }

  @override
  String get battleMatchCancelledGeneric => 'Матч был отменён';

  @override
  String get battleConnectionLostMatch =>
      'Соединение с комнатой прервано. Матч остановлен.';

  @override
  String get battleErrInsufficientBalance => 'Недостаточно монет для генерации';

  @override
  String get battleErrAiRateLimited =>
      'Подождите несколько секунд перед следующим запросом';

  @override
  String get battleErrAiBusy =>
      'Генерация уже выполняется, дождитесь результата';

  @override
  String get battleErrAiGenerationFailed =>
      'Не удалось сгенерировать вопросы. Монеты возвращены.';

  @override
  String get battleErrAiUnavailable => 'ИИ-генерация сейчас недоступна';

  @override
  String get battleErrAiTopicTooShort =>
      'Тема должна содержать минимум 3 символа';

  @override
  String get battleErrAiTopicTooLong => 'Тема не должна превышать 150 символов';

  @override
  String get battleErrRoomNotFound => 'Комната с таким кодом не найдена';

  @override
  String get battleErrRoomExpired => 'Время жизни комнаты истекло';

  @override
  String get battleErrMatchStarted => 'Матч в этой комнате уже начался';

  @override
  String get battleErrRoomFull => 'В комнате больше нет свободных мест';

  @override
  String get battleErrBattlefieldNotFound => 'Поле битвы не найдено';

  @override
  String get battleErrForbidden => 'Недостаточно прав для этого действия';

  @override
  String get battleErrUnauthorized => 'Войдите в аккаунт, чтобы продолжить';

  @override
  String get battleErrAuthExpired =>
      'Сессия истекла или недействительна. Войдите в аккаунт снова.';

  @override
  String get battleErrNotEnoughQuestions =>
      'В поле битвы должно быть минимум 3 вопроса';

  @override
  String get battleErrNotEnoughPlayers => 'Нужно минимум 2 игрока для старта';

  @override
  String get battleErrNotHost => 'Это действие доступно только хосту';

  @override
  String get battleErrAlreadyAnswered => 'Ответ на этот вопрос уже отправлен';

  @override
  String get battleErrGeneric =>
      'Не удалось выполнить запрос. Попробуйте снова.';

  @override
  String get battleValTitleRequired => 'Введите название поля битвы';

  @override
  String get battleValMaxQuestionsRange =>
      'Лимит вопросов должен быть от 3 до 100';

  @override
  String battleValQuestionTextEmpty(int number) {
    return 'Вопрос $number: введите текст вопроса';
  }

  @override
  String battleValQuestionTextLimit(int number) {
    return 'Вопрос $number: превышен лимит (350 симв. / 50 слов)';
  }

  @override
  String battleValPickerLabelLimit(int number) {
    return 'Вопрос $number: метка длиннее 25 симв. или 3 слов';
  }

  @override
  String battleValOptionEmpty(int number) {
    return 'Вопрос $number: заполните все варианты ответа';
  }

  @override
  String battleValOptionLimit(int number) {
    return 'Вопрос $number: вариант превышает 400 симв. / 50 слов';
  }

  @override
  String battleValOptionsDuplicate(int number) {
    return 'Вопрос $number: варианты ответа не должны повторяться';
  }

  @override
  String get accountSettingsTitle => 'Данные аккаунта';

  @override
  String get accountPersonalInfoSection => 'Личные данные';

  @override
  String get accountSecuritySection => 'Безопасность и пароль';

  @override
  String get accountPasswordSectionSubtitle =>
      'Введите текущий пароль и задайте новый для защиты аккаунта';

  @override
  String get accountEmailOptionalLabel => 'Электронная почта (необязательно)';

  @override
  String get accountCurrentPasswordLabel => 'Текущий пароль';

  @override
  String get accountSaveProfileButton => 'Сохранить данные';

  @override
  String get accountChangePasswordButton => 'Изменить пароль';

  @override
  String get accountPasswordChangedSuccess => 'Пароль успешно изменён';

  @override
  String get accountPasswordSameAsCurrent =>
      'Новый пароль должен отличаться от текущего';

  @override
  String get accountUsernameTooShort => 'Минимум 3 символа';

  @override
  String get lessonEditorVideoTitle => 'Видео к уроку';

  @override
  String get lessonVideoUrlLabel => 'Ссылка на видео (необязательно)';

  @override
  String get lessonVideoUrlHint => 'https://youtube.com/watch?v=...';

  @override
  String get lessonVideoInvalidUrl =>
      'Введите корректную ссылку (http:// или https://)';

  @override
  String get lessonWatchVideoButton => 'Смотреть видео';

  @override
  String get lessonVideoCopyLinkTooltip => 'Скопировать ссылку';

  @override
  String get lessonVideoLinkCopied => 'Ссылка на видео скопирована';

  @override
  String get lessonVideoOpenError => 'Не удалось открыть ссылку на видео';

  @override
  String get lessonVideoBadge => 'Видео';

  @override
  String get lessonContentOrVideoRequired =>
      'Добавьте текст теории или ссылку на видео';
}
