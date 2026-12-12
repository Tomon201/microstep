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
  String get reviewsEmptyTitle => 'Пока нет отзывов — станьте первым!';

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
    return 'Есть ошибки ($count) — быстрая тренировка 2 мин';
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
  String get coursePriceCoinsLabel => 'Стоимость (монеты, 0 — бесплатно)';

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
  String get homeGreetingSubtitle => '5 минут в день — и тема освоена';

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
}
