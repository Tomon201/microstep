import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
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
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'MicroStep'**
  String get appTitle;

  /// No description provided for @navCourses.
  ///
  /// In ru, this message translates to:
  /// **'Курсы'**
  String get navCourses;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @navFolders.
  ///
  /// In ru, this message translates to:
  /// **'Папки'**
  String get navFolders;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @continueLearning.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get continueLearning;

  /// No description provided for @mistakesWorkoutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Работа над ошибками'**
  String get mistakesWorkoutTitle;

  /// No description provided for @mistakesEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибок нет, отличная работа!'**
  String get mistakesEmptyTitle;

  /// No description provided for @mistakesEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Продолжайте проходить 5-минутные уроки и карточки терминов.'**
  String get mistakesEmptySubtitle;

  /// No description provided for @topCoursesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Топ курсов'**
  String get topCoursesTitle;

  /// No description provided for @coursesEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Курсы пока не найдены'**
  String get coursesEmptyTitle;

  /// No description provided for @coursesEmptyCta.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс'**
  String get coursesEmptyCta;

  /// No description provided for @foldersEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Папок пока нет'**
  String get foldersEmptyTitle;

  /// No description provided for @foldersEmptyCta.
  ///
  /// In ru, this message translates to:
  /// **'Создать папку'**
  String get foldersEmptyCta;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'В избранном пока нет слов'**
  String get favoritesEmptyTitle;

  /// No description provided for @reviewsEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет отзывов. Станьте первым!'**
  String get reviewsEmptyTitle;

  /// No description provided for @saveLessonTermsToCards.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить термины из урока в карточки'**
  String get saveLessonTermsToCards;

  /// No description provided for @repeatHardTerms.
  ///
  /// In ru, this message translates to:
  /// **'Повторить сложные'**
  String get repeatHardTerms;

  /// No description provided for @studyAllTerms.
  ///
  /// In ru, this message translates to:
  /// **'Учить все слова'**
  String get studyAllTerms;

  /// No description provided for @studyOnlyFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Только избранные'**
  String get studyOnlyFavorites;

  /// No description provided for @modeFlashcards.
  ///
  /// In ru, this message translates to:
  /// **'Карточки'**
  String get modeFlashcards;

  /// No description provided for @modeLearn.
  ///
  /// In ru, this message translates to:
  /// **'Заучивание'**
  String get modeLearn;

  /// No description provided for @modeMatch.
  ///
  /// In ru, this message translates to:
  /// **'Подбор'**
  String get modeMatch;

  /// No description provided for @modeTest.
  ///
  /// In ru, this message translates to:
  /// **'Тест'**
  String get modeTest;

  /// No description provided for @masteryNew.
  ///
  /// In ru, this message translates to:
  /// **'Новые'**
  String get masteryNew;

  /// No description provided for @masteryLearning.
  ///
  /// In ru, this message translates to:
  /// **'В процессе'**
  String get masteryLearning;

  /// No description provided for @masteryMastered.
  ///
  /// In ru, this message translates to:
  /// **'Выучено'**
  String get masteryMastered;

  /// No description provided for @aiStepPlanning.
  ///
  /// In ru, this message translates to:
  /// **'Составляем план…'**
  String get aiStepPlanning;

  /// No description provided for @aiStepWritingLessons.
  ///
  /// In ru, this message translates to:
  /// **'Пишем уроки 1–5…'**
  String get aiStepWritingLessons;

  /// No description provided for @aiStepDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get aiStepDone;

  /// No description provided for @retryAction.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retryAction;

  /// No description provided for @errorNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения к интернету. Доступны скачанные курсы и карточки.'**
  String get errorNetwork;

  /// No description provided for @errorServerColdStart.
  ///
  /// In ru, this message translates to:
  /// **'Сервер просыпается или временно недоступен. Попробуйте ещё раз.'**
  String get errorServerColdStart;

  /// No description provided for @errorAiInvalidResponse.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось распознать ответ ИИ. Попробуйте уточнить тему.'**
  String get errorAiInvalidResponse;

  /// No description provided for @errorUnauthorized.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла. Войдите в аккаунт снова.'**
  String get errorUnauthorized;

  /// No description provided for @authSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'5-минутные уроки, ИИ-курсы и карточки терминов'**
  String get authSubtitle;

  /// No description provided for @authLoginTab.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get authLoginTab;

  /// No description provided for @authRegisterTab.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get authRegisterTab;

  /// No description provided for @authUsernameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Логин'**
  String get authUsernameLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get authPasswordLabel;

  /// No description provided for @authDisplayNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя (необязательно)'**
  String get authDisplayNameLabel;

  /// No description provided for @authEmailOptionalLabel.
  ///
  /// In ru, this message translates to:
  /// **'Почта для восстановления (необязательно)'**
  String get authEmailOptionalLabel;

  /// No description provided for @authLoginButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get authLoginButton;

  /// No description provided for @authRegisterButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get authRegisterButton;

  /// No description provided for @authForgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get authForgotPassword;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление пароля'**
  String get authResetPasswordTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get authEmailLabel;

  /// No description provided for @authSendResetToken.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код'**
  String get authSendResetToken;

  /// No description provided for @authResetTokenLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код сброса'**
  String get authResetTokenLabel;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль'**
  String get authNewPasswordLabel;

  /// No description provided for @authResetPasswordButton.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить пароль'**
  String get authResetPasswordButton;

  /// No description provided for @authFieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните это поле'**
  String get authFieldRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 6 символов'**
  String get authPasswordTooShort;

  /// No description provided for @commonSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get commonEdit;

  /// No description provided for @commonCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get commonCreate;

  /// No description provided for @commonDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get commonDone;

  /// No description provided for @commonNext.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get commonNext;

  /// No description provided for @commonFinish.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get commonFinish;

  /// No description provided for @commonCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get commonCheck;

  /// No description provided for @commonSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск…'**
  String get commonSearch;

  /// No description provided for @commonPublic.
  ///
  /// In ru, this message translates to:
  /// **'Публичный'**
  String get commonPublic;

  /// No description provided for @commonPrivate.
  ///
  /// In ru, this message translates to:
  /// **'Приватный'**
  String get commonPrivate;

  /// No description provided for @commonFree.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатно'**
  String get commonFree;

  /// No description provided for @commonCoinsShort.
  ///
  /// In ru, this message translates to:
  /// **'монет'**
  String get commonCoinsShort;

  /// No description provided for @commonMinutesShort.
  ///
  /// In ru, this message translates to:
  /// **'мин'**
  String get commonMinutesShort;

  /// No description provided for @commonLessonsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} ур.'**
  String commonLessonsCount(int count);

  /// No description provided for @commonTermsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} слов'**
  String commonTermsCount(int count);

  /// No description provided for @commonModulesCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} мод.'**
  String commonModulesCount(int count);

  /// No description provided for @commonLevelShort.
  ///
  /// In ru, this message translates to:
  /// **'Ур. {level}'**
  String commonLevelShort(int level);

  /// No description provided for @commonXpAwarded.
  ///
  /// In ru, this message translates to:
  /// **'+{xp} XP'**
  String commonXpAwarded(int xp);

  /// No description provided for @coursesAllTitle.
  ///
  /// In ru, this message translates to:
  /// **'Все курсы'**
  String get coursesAllTitle;

  /// No description provided for @coursesSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск курсов…'**
  String get coursesSearchHint;

  /// No description provided for @coursesSortNewest.
  ///
  /// In ru, this message translates to:
  /// **'Новые'**
  String get coursesSortNewest;

  /// No description provided for @coursesSortTop.
  ///
  /// In ru, this message translates to:
  /// **'По рейтингу'**
  String get coursesSortTop;

  /// No description provided for @coursesSortFree.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатные'**
  String get coursesSortFree;

  /// No description provided for @coursesFilterMine.
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get coursesFilterMine;

  /// No description provided for @coursesCreateManual.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс вручную'**
  String get coursesCreateManual;

  /// No description provided for @coursesCreateWithAi.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс с ИИ'**
  String get coursesCreateWithAi;

  /// No description provided for @coursesAiBadge.
  ///
  /// In ru, this message translates to:
  /// **'ИИ'**
  String get coursesAiBadge;

  /// No description provided for @coursesOfflineBadge.
  ///
  /// In ru, this message translates to:
  /// **'Оффлайн'**
  String get coursesOfflineBadge;

  /// No description provided for @coursesPendingMistakes.
  ///
  /// In ru, this message translates to:
  /// **'Есть ошибки ({count}): быстрая тренировка 2 мин'**
  String coursesPendingMistakes(int count);

  /// No description provided for @coursesOpenButton.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get coursesOpenButton;

  /// No description provided for @coursesEnrollButton.
  ///
  /// In ru, this message translates to:
  /// **'Записаться на курс'**
  String get coursesEnrollButton;

  /// No description provided for @coursesEnrolledLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вы записаны'**
  String get coursesEnrolledLabel;

  /// No description provided for @coursesDownloadOffline.
  ///
  /// In ru, this message translates to:
  /// **'Скачать оффлайн'**
  String get coursesDownloadOffline;

  /// No description provided for @coursesDownloadedOffline.
  ///
  /// In ru, this message translates to:
  /// **'Доступно оффлайн'**
  String get coursesDownloadedOffline;

  /// No description provided for @coursesLessonsSection.
  ///
  /// In ru, this message translates to:
  /// **'Уроки курса'**
  String get coursesLessonsSection;

  /// No description provided for @coursesNoLessonsYet.
  ///
  /// In ru, this message translates to:
  /// **'В курсе пока нет уроков'**
  String get coursesNoLessonsYet;

  /// No description provided for @coursesReviewsSection.
  ///
  /// In ru, this message translates to:
  /// **'Комментарии и оценки'**
  String get coursesReviewsSection;

  /// No description provided for @coursesWriteReview.
  ///
  /// In ru, this message translates to:
  /// **'Оставить отзыв'**
  String get coursesWriteReview;

  /// No description provided for @coursesEditReview.
  ///
  /// In ru, this message translates to:
  /// **'Изменить отзыв'**
  String get coursesEditReview;

  /// No description provided for @coursesReviewHint.
  ///
  /// In ru, this message translates to:
  /// **'Поделитесь впечатлением о курсе…'**
  String get coursesReviewHint;

  /// No description provided for @coursesSubmitReview.
  ///
  /// In ru, this message translates to:
  /// **'Отправить отзыв'**
  String get coursesSubmitReview;

  /// No description provided for @coursesAuthorPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Автор: {name}'**
  String coursesAuthorPrefix(String name);

  /// No description provided for @coursesProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс: {percent}%'**
  String coursesProgressLabel(int percent);

  /// No description provided for @difficultyBeginner.
  ///
  /// In ru, this message translates to:
  /// **'Начальный'**
  String get difficultyBeginner;

  /// No description provided for @difficultyIntermediate.
  ///
  /// In ru, this message translates to:
  /// **'Средний'**
  String get difficultyIntermediate;

  /// No description provided for @difficultyAdvanced.
  ///
  /// In ru, this message translates to:
  /// **'Продвинутый'**
  String get difficultyAdvanced;

  /// No description provided for @lessonTheoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Теория'**
  String get lessonTheoryTitle;

  /// No description provided for @lessonKeyTermsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключевые термины урока'**
  String get lessonKeyTermsTitle;

  /// No description provided for @lessonStartQuiz.
  ///
  /// In ru, this message translates to:
  /// **'Перейти к проверке'**
  String get lessonStartQuiz;

  /// No description provided for @lessonCompleteWithoutQuiz.
  ///
  /// In ru, this message translates to:
  /// **'Завершить урок'**
  String get lessonCompleteWithoutQuiz;

  /// No description provided for @lessonQuestionProgress.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {current} из {total}'**
  String lessonQuestionProgress(int current, int total);

  /// No description provided for @lessonTypeAnswerHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите ваш ответ…'**
  String get lessonTypeAnswerHint;

  /// No description provided for @lessonCorrectFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Правильно!'**
  String get lessonCorrectFeedback;

  /// No description provided for @lessonWrongFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Неверно. Правильный ответ: {answer}'**
  String lessonWrongFeedback(String answer);

  /// No description provided for @lessonCompletedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Урок пройден!'**
  String get lessonCompletedTitle;

  /// No description provided for @lessonScoreLabel.
  ///
  /// In ru, this message translates to:
  /// **'Результат: {score} / {maxScore}'**
  String lessonScoreLabel(int score, int maxScore);

  /// No description provided for @lessonMistakesRecorded.
  ///
  /// In ru, this message translates to:
  /// **'Ошибок добавлено в тренировку: {count}'**
  String lessonMistakesRecorded(int count);

  /// No description provided for @lessonTermsExportedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Термины сохранены в модуль «{title}»'**
  String lessonTermsExportedSuccess(String title);

  /// No description provided for @lessonModuleTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Название нового модуля карточек'**
  String get lessonModuleTitleHint;

  /// No description provided for @lessonBackToCourse.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться к курсу'**
  String get lessonBackToCourse;

  /// No description provided for @courseEditorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создание курса'**
  String get courseEditorTitle;

  /// No description provided for @courseTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название курса'**
  String get courseTitleLabel;

  /// No description provided for @courseDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get courseDescriptionLabel;

  /// No description provided for @courseCoverUrlLabel.
  ///
  /// In ru, this message translates to:
  /// **'URL обложки (необязательно)'**
  String get courseCoverUrlLabel;

  /// No description provided for @courseCategoryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get courseCategoryLabel;

  /// No description provided for @courseTagsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Теги (через запятую)'**
  String get courseTagsLabel;

  /// No description provided for @courseDifficultyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сложность'**
  String get courseDifficultyLabel;

  /// No description provided for @coursePriceCoinsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость (монеты, 0 = бесплатно)'**
  String get coursePriceCoinsLabel;

  /// No description provided for @coursePublicSwitch.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать для всех'**
  String get coursePublicSwitch;

  /// No description provided for @courseAddLessonButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить занятие'**
  String get courseAddLessonButton;

  /// No description provided for @coursePublishButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить курс'**
  String get coursePublishButton;

  /// No description provided for @lessonEditorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Занятие'**
  String get lessonEditorTitle;

  /// No description provided for @lessonTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название урока'**
  String get lessonTitleLabel;

  /// No description provided for @lessonMinutesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Длительность (мин)'**
  String get lessonMinutesLabel;

  /// No description provided for @lessonTheoryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст теории (Markdown)'**
  String get lessonTheoryLabel;

  /// No description provided for @lessonQuizzesSection.
  ///
  /// In ru, this message translates to:
  /// **'Проверочные задания'**
  String get lessonQuizzesSection;

  /// No description provided for @lessonAddQuizButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вопрос'**
  String get lessonAddQuizButton;

  /// No description provided for @lessonQuizPromptLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст вопроса'**
  String get lessonQuizPromptLabel;

  /// No description provided for @lessonQuizTypeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тип задания'**
  String get lessonQuizTypeLabel;

  /// No description provided for @lessonQuizTypeSingle.
  ///
  /// In ru, this message translates to:
  /// **'Один вариант'**
  String get lessonQuizTypeSingle;

  /// No description provided for @lessonQuizTypeMultiple.
  ///
  /// In ru, this message translates to:
  /// **'Несколько вариантов'**
  String get lessonQuizTypeMultiple;

  /// No description provided for @lessonQuizTypeTrueFalse.
  ///
  /// In ru, this message translates to:
  /// **'Верно / Неверно'**
  String get lessonQuizTypeTrueFalse;

  /// No description provided for @lessonQuizTypeText.
  ///
  /// In ru, this message translates to:
  /// **'Текстовый ввод'**
  String get lessonQuizTypeText;

  /// No description provided for @lessonQuizOptionsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Варианты (по одному на строку)'**
  String get lessonQuizOptionsLabel;

  /// No description provided for @lessonQuizCorrectIndexLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер правильного варианта (с 1)'**
  String get lessonQuizCorrectIndexLabel;

  /// No description provided for @lessonQuizCorrectTextLabel.
  ///
  /// In ru, this message translates to:
  /// **'Правильный ответ'**
  String get lessonQuizCorrectTextLabel;

  /// No description provided for @lessonQuizExplanationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пояснение (необязательно)'**
  String get lessonQuizExplanationLabel;

  /// No description provided for @lessonAddTermButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить термин'**
  String get lessonAddTermButton;

  /// No description provided for @lessonTermLabel.
  ///
  /// In ru, this message translates to:
  /// **'Термин'**
  String get lessonTermLabel;

  /// No description provided for @lessonDefinitionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Определение'**
  String get lessonDefinitionLabel;

  /// No description provided for @aiCourseTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс с ИИ'**
  String get aiCourseTitle;

  /// No description provided for @aiTopicLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема курса'**
  String get aiTopicLabel;

  /// No description provided for @aiTopicHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: Основы Flutter BLoC'**
  String get aiTopicHint;

  /// No description provided for @aiLanguageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык курса'**
  String get aiLanguageLabel;

  /// No description provided for @aiLessonsCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Количество уроков'**
  String get aiLessonsCountLabel;

  /// No description provided for @aiExtraPromptLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительные пожелания (необязательно)'**
  String get aiExtraPromptLabel;

  /// No description provided for @aiNotesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заметки / конспект (необязательно)'**
  String get aiNotesLabel;

  /// No description provided for @aiCostNotice.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость генерации: {coins} монет'**
  String aiCostNotice(int coins);

  /// No description provided for @aiGenerateButton.
  ///
  /// In ru, this message translates to:
  /// **'Сгенерировать курс'**
  String get aiGenerateButton;

  /// No description provided for @aiPreviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Предпросмотр курса'**
  String get aiPreviewTitle;

  /// No description provided for @aiPreviewHint.
  ///
  /// In ru, this message translates to:
  /// **'Вы можете отредактировать название, описание и уроки перед сохранением.'**
  String get aiPreviewHint;

  /// No description provided for @aiSaveCourseButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить курс'**
  String get aiSaveCourseButton;

  /// No description provided for @foldersTabMy.
  ///
  /// In ru, this message translates to:
  /// **'Мои папки'**
  String get foldersTabMy;

  /// No description provided for @foldersTabPublic.
  ///
  /// In ru, this message translates to:
  /// **'Публичные'**
  String get foldersTabPublic;

  /// No description provided for @foldersSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск папок…'**
  String get foldersSearchHint;

  /// No description provided for @foldersCreateFolder.
  ///
  /// In ru, this message translates to:
  /// **'Новая папка'**
  String get foldersCreateFolder;

  /// No description provided for @foldersCreateModule.
  ///
  /// In ru, this message translates to:
  /// **'Новый модуль'**
  String get foldersCreateModule;

  /// No description provided for @foldersTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название папки'**
  String get foldersTitleLabel;

  /// No description provided for @foldersDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get foldersDescriptionLabel;

  /// No description provided for @foldersSaveAction.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить себе'**
  String get foldersSaveAction;

  /// No description provided for @foldersSavedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get foldersSavedLabel;

  /// No description provided for @foldersModulesSection.
  ///
  /// In ru, this message translates to:
  /// **'Модули в папке'**
  String get foldersModulesSection;

  /// No description provided for @foldersNoModulesYet.
  ///
  /// In ru, this message translates to:
  /// **'В папке пока нет модулей'**
  String get foldersNoModulesYet;

  /// No description provided for @moduleTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название модуля'**
  String get moduleTitleLabel;

  /// No description provided for @moduleDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание модуля'**
  String get moduleDescriptionLabel;

  /// No description provided for @moduleDisplaySettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки показа'**
  String get moduleDisplaySettings;

  /// No description provided for @moduleShowTermFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала термин'**
  String get moduleShowTermFirst;

  /// No description provided for @moduleShowDefFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала перевод'**
  String get moduleShowDefFirst;

  /// No description provided for @moduleShuffleTerms.
  ///
  /// In ru, this message translates to:
  /// **'Случайный порядок'**
  String get moduleShuffleTerms;

  /// No description provided for @moduleAddTerm.
  ///
  /// In ru, this message translates to:
  /// **'Добавить слово'**
  String get moduleAddTerm;

  /// No description provided for @moduleSmartImport.
  ///
  /// In ru, this message translates to:
  /// **'Умный импорт'**
  String get moduleSmartImport;

  /// No description provided for @moduleTermsSection.
  ///
  /// In ru, this message translates to:
  /// **'Список слов'**
  String get moduleTermsSection;

  /// No description provided for @moduleNoTermsYet.
  ///
  /// In ru, this message translates to:
  /// **'В модуле пока нет слов'**
  String get moduleNoTermsYet;

  /// No description provided for @moduleTapToFlip.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на карточку, чтобы перевернуть'**
  String get moduleTapToFlip;

  /// No description provided for @moduleFrontSide.
  ///
  /// In ru, this message translates to:
  /// **'Термин'**
  String get moduleFrontSide;

  /// No description provided for @moduleBackSide.
  ///
  /// In ru, this message translates to:
  /// **'Определение'**
  String get moduleBackSide;

  /// No description provided for @moduleStillLearning.
  ///
  /// In ru, this message translates to:
  /// **'Ещё учу'**
  String get moduleStillLearning;

  /// No description provided for @moduleKnowIt.
  ///
  /// In ru, this message translates to:
  /// **'Знаю'**
  String get moduleKnowIt;

  /// No description provided for @moduleMatchInstruction.
  ///
  /// In ru, this message translates to:
  /// **'Сопоставьте термины и определения'**
  String get moduleMatchInstruction;

  /// No description provided for @moduleSessionFinished.
  ///
  /// In ru, this message translates to:
  /// **'Тренировка завершена!'**
  String get moduleSessionFinished;

  /// No description provided for @moduleLearnedCount.
  ///
  /// In ru, this message translates to:
  /// **'Выучено: {count}'**
  String moduleLearnedCount(int count);

  /// No description provided for @moduleMistakesCount.
  ///
  /// In ru, this message translates to:
  /// **'Ошибок: {count}'**
  String moduleMistakesCount(int count);

  /// No description provided for @moduleBackToModule.
  ///
  /// In ru, this message translates to:
  /// **'К модулю'**
  String get moduleBackToModule;

  /// No description provided for @smartImportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Умный импорт слов'**
  String get smartImportTitle;

  /// No description provided for @smartImportPasteLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте текст со словами'**
  String get smartImportPasteLabel;

  /// No description provided for @smartImportPasteHint.
  ///
  /// In ru, this message translates to:
  /// **'Пример:\napple[niko]яблоко\nbook[niko]книга'**
  String get smartImportPasteHint;

  /// No description provided for @smartImportTermDelimiter.
  ///
  /// In ru, this message translates to:
  /// **'Разделитель слова и перевода'**
  String get smartImportTermDelimiter;

  /// No description provided for @smartImportCardDelimiter.
  ///
  /// In ru, this message translates to:
  /// **'Разделитель карточек (Enter по умолчанию)'**
  String get smartImportCardDelimiter;

  /// No description provided for @smartImportReplaceSwitch.
  ///
  /// In ru, this message translates to:
  /// **'Заменить существующие слова'**
  String get smartImportReplaceSwitch;

  /// No description provided for @smartImportPreviewCount.
  ///
  /// In ru, this message translates to:
  /// **'Распознано карточек: {count}'**
  String smartImportPreviewCount(int count);

  /// No description provided for @smartImportSkippedCount.
  ///
  /// In ru, this message translates to:
  /// **'Пропущено строк: {count}'**
  String smartImportSkippedCount(int count);

  /// No description provided for @smartImportCommitButton.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать ({count})'**
  String smartImportCommitButton(int count);

  /// No description provided for @mistakesSourceLesson.
  ///
  /// In ru, this message translates to:
  /// **'Из урока'**
  String get mistakesSourceLesson;

  /// No description provided for @mistakesSourceFlashcard.
  ///
  /// In ru, this message translates to:
  /// **'Из карточек'**
  String get mistakesSourceFlashcard;

  /// No description provided for @mistakesEstimatedTime.
  ///
  /// In ru, this message translates to:
  /// **'~{minutes} мин · Осталось: {count}'**
  String mistakesEstimatedTime(int minutes, int count);

  /// No description provided for @mistakesCompletedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибки отработаны!'**
  String get mistakesCompletedTitle;

  /// No description provided for @mistakesResolvedCount.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено: {count}'**
  String mistakesResolvedCount(int count);

  /// No description provided for @mistakesRemainingCount.
  ///
  /// In ru, this message translates to:
  /// **'Осталось нерешённых: {count}'**
  String mistakesRemainingCount(int count);

  /// No description provided for @profileEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get profileEditTitle;

  /// No description provided for @profileDisplayNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Отображаемое имя'**
  String get profileDisplayNameLabel;

  /// No description provided for @profileBioLabel.
  ///
  /// In ru, this message translates to:
  /// **'О себе'**
  String get profileBioLabel;

  /// No description provided for @profileAvatarUrlLabel.
  ///
  /// In ru, this message translates to:
  /// **'URL аватарки'**
  String get profileAvatarUrlLabel;

  /// No description provided for @profileStreakTitle.
  ///
  /// In ru, this message translates to:
  /// **'Стрик'**
  String get profileStreakTitle;

  /// No description provided for @profileStreakDays.
  ///
  /// In ru, this message translates to:
  /// **'{days} дн.'**
  String profileStreakDays(int days);

  /// No description provided for @profileLongestStreak.
  ///
  /// In ru, this message translates to:
  /// **'Рекорд: {days} дн.'**
  String profileLongestStreak(int days);

  /// No description provided for @profileBalanceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Баланс'**
  String get profileBalanceTitle;

  /// No description provided for @profileGetCoinsButton.
  ///
  /// In ru, this message translates to:
  /// **'Получить валюту'**
  String get profileGetCoinsButton;

  /// No description provided for @profileHeatmapTitle.
  ///
  /// In ru, this message translates to:
  /// **'Активность'**
  String get profileHeatmapTitle;

  /// No description provided for @profileHeatmapLess.
  ///
  /// In ru, this message translates to:
  /// **'Меньше'**
  String get profileHeatmapLess;

  /// No description provided for @profileHeatmapMore.
  ///
  /// In ru, this message translates to:
  /// **'Больше'**
  String get profileHeatmapMore;

  /// No description provided for @profileHeatmapDayDetails.
  ///
  /// In ru, this message translates to:
  /// **'{date}: уроков {lessons}, карточек {cards}, +{xp} XP'**
  String profileHeatmapDayDetails(String date, int lessons, int cards, int xp);

  /// No description provided for @profileStatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get profileStatsTitle;

  /// No description provided for @profileStatStudyDays.
  ///
  /// In ru, this message translates to:
  /// **'Дней учёбы'**
  String get profileStatStudyDays;

  /// No description provided for @profileStatLessons.
  ///
  /// In ru, this message translates to:
  /// **'Уроков'**
  String get profileStatLessons;

  /// No description provided for @profileStatCards.
  ///
  /// In ru, this message translates to:
  /// **'Карточек'**
  String get profileStatCards;

  /// No description provided for @profileStatMistakesFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено ошибок'**
  String get profileStatMistakesFixed;

  /// No description provided for @profileStatMinutes.
  ///
  /// In ru, this message translates to:
  /// **'Минут'**
  String get profileStatMinutes;

  /// No description provided for @profileCreatedCoursesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Созданные курсы'**
  String get profileCreatedCoursesTitle;

  /// No description provided for @profileEnrolledCoursesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изучаемые курсы'**
  String get profileEnrolledCoursesTitle;

  /// No description provided for @profileNoCoursesYet.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get profileNoCoursesYet;

  /// No description provided for @walletTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игровая валюта'**
  String get walletTitle;

  /// No description provided for @walletCurrentBalance.
  ///
  /// In ru, this message translates to:
  /// **'Текущий баланс'**
  String get walletCurrentBalance;

  /// No description provided for @walletSimulatedNote.
  ///
  /// In ru, this message translates to:
  /// **'Тестовая покупка без реального списания средств (MVP).'**
  String get walletSimulatedNote;

  /// No description provided for @walletPackSmall.
  ///
  /// In ru, this message translates to:
  /// **'Стартовый пакет (+100)'**
  String get walletPackSmall;

  /// No description provided for @walletPackMedium.
  ///
  /// In ru, this message translates to:
  /// **'Оптимальный пакет (+300)'**
  String get walletPackMedium;

  /// No description provided for @walletPackLarge.
  ///
  /// In ru, this message translates to:
  /// **'Максимум (+1000)'**
  String get walletPackLarge;

  /// No description provided for @walletTransactionsTitle.
  ///
  /// In ru, this message translates to:
  /// **'История операций'**
  String get walletTransactionsTitle;

  /// No description provided for @walletNoTransactions.
  ///
  /// In ru, this message translates to:
  /// **'Операций пока нет'**
  String get walletNoTransactions;

  /// No description provided for @walletPurchasedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Начислено +{coins} монет'**
  String walletPurchasedSuccess(int coins);

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системная'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса'**
  String get settingsLanguageSection;

  /// No description provided for @settingsRemindersSection.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания об учёбе'**
  String get settingsRemindersSection;

  /// No description provided for @settingsRemindersToggle.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневное напоминание'**
  String get settingsRemindersToggle;

  /// No description provided for @settingsReminderTimeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время напоминания'**
  String get settingsReminderTimeLabel;

  /// No description provided for @settingsAccountSection.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get settingsAccountSection;

  /// No description provided for @settingsBindEmailButton.
  ///
  /// In ru, this message translates to:
  /// **'Привязать почту'**
  String get settingsBindEmailButton;

  /// No description provided for @settingsEmailBound.
  ///
  /// In ru, this message translates to:
  /// **'Почта: {email}'**
  String settingsEmailBound(String email);

  /// No description provided for @settingsLogoutButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get settingsLogoutButton;

  /// No description provided for @settingsOfflineSection.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн-доступ'**
  String get settingsOfflineSection;

  /// No description provided for @settingsOfflineDownloadToggle.
  ///
  /// In ru, this message translates to:
  /// **'Скачивание курсов (офлайн)'**
  String get settingsOfflineDownloadToggle;

  /// No description provided for @onboardingSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get onboardingSkip;

  /// No description provided for @onboardingStartButton.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get onboardingStartButton;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In ru, this message translates to:
  /// **'Преврати обучение в привычку'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'Короткие 5-минутные занятия без длинных лекций и перегрузки.'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In ru, this message translates to:
  /// **'Карточки и умные термины'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте термины из уроков в карточки, учите в 4 режимах и исправляйте ошибки за 2 минуты.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In ru, this message translates to:
  /// **'ИИ-ассистент и серия дней'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создавайте курсы на любую тему с помощью ИИ и отслеживайте прогресс на тепловой карте.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @authLoginOrEmailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Логин или почта'**
  String get authLoginOrEmailLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authUsernameInvalidFormat.
  ///
  /// In ru, this message translates to:
  /// **'Только латинские буквы, цифры, точка, дефис или _'**
  String get authUsernameInvalidFormat;

  /// No description provided for @authOrDivider.
  ///
  /// In ru, this message translates to:
  /// **'или'**
  String get authOrDivider;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In ru, this message translates to:
  /// **'Войти как гость'**
  String get authContinueAsGuest;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта?'**
  String get authNoAccountPrompt;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт?'**
  String get authHaveAccountPrompt;

  /// No description provided for @authSwitchToRegister.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get authSwitchToRegister;

  /// No description provided for @authSwitchToLogin.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get authSwitchToLogin;

  /// No description provided for @authGuestBadge.
  ///
  /// In ru, this message translates to:
  /// **'Гостевой режим'**
  String get authGuestBadge;

  /// No description provided for @mediaPickGalleryOrFile.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать фото с устройства'**
  String get mediaPickGalleryOrFile;

  /// No description provided for @mediaPickCamera.
  ///
  /// In ru, this message translates to:
  /// **'Сделать фото'**
  String get mediaPickCamera;

  /// No description provided for @mediaEnterUrlAction.
  ///
  /// In ru, this message translates to:
  /// **'Указать ссылку (URL)'**
  String get mediaEnterUrlAction;

  /// No description provided for @mediaUploading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка изображения…'**
  String get mediaUploading;

  /// No description provided for @mediaUploadSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Изображение загружено'**
  String get mediaUploadSuccess;

  /// No description provided for @mediaRemoveImage.
  ///
  /// In ru, this message translates to:
  /// **'Удалить изображение'**
  String get mediaRemoveImage;

  /// No description provided for @walletConditionalDisclaimer.
  ///
  /// In ru, this message translates to:
  /// **'Цены условные. Это внутренняя валюта, реальные деньги не списываются.'**
  String get walletConditionalDisclaimer;

  /// No description provided for @homeGreeting.
  ///
  /// In ru, this message translates to:
  /// **'Привет, {name}!'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'5 минут в день, и тема освоена'**
  String get homeGreetingSubtitle;

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания об учёбе'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeRemindersDisabledNote.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневные напоминания выключены'**
  String get homeRemindersDisabledNote;

  /// No description provided for @homeOpenSettingsAction.
  ///
  /// In ru, this message translates to:
  /// **'Открыть настройки'**
  String get homeOpenSettingsAction;

  /// No description provided for @continueLearningFull.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить обучение'**
  String get continueLearningFull;

  /// No description provided for @quickActionContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get quickActionContinue;

  /// No description provided for @quickActionCreateAi.
  ///
  /// In ru, this message translates to:
  /// **'Создать с ИИ'**
  String get quickActionCreateAi;

  /// No description provided for @quickActionCreateCourse.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс'**
  String get quickActionCreateCourse;

  /// No description provided for @quickActionImportWords.
  ///
  /// In ru, this message translates to:
  /// **'Импорт слов'**
  String get quickActionImportWords;

  /// No description provided for @quickActionNoContinueCourse.
  ///
  /// In ru, this message translates to:
  /// **'Откройте любой курс из каталога, чтобы начать'**
  String get quickActionNoContinueCourse;

  /// No description provided for @quickImportDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый импорт слов'**
  String get quickImportDialogTitle;

  /// No description provided for @quickImportStartAction.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать'**
  String get quickImportStartAction;

  /// No description provided for @quickImportOpenFolders.
  ///
  /// In ru, this message translates to:
  /// **'Открыть папки'**
  String get quickImportOpenFolders;

  /// No description provided for @categoryAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get categoryAll;

  /// No description provided for @categoryProgramming.
  ///
  /// In ru, this message translates to:
  /// **'Программирование'**
  String get categoryProgramming;

  /// No description provided for @categoryLanguages.
  ///
  /// In ru, this message translates to:
  /// **'Языки'**
  String get categoryLanguages;

  /// No description provided for @categoryDesign.
  ///
  /// In ru, this message translates to:
  /// **'Дизайн'**
  String get categoryDesign;

  /// No description provided for @categoryBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Бизнес'**
  String get categoryBusiness;

  /// No description provided for @categoryScience.
  ///
  /// In ru, this message translates to:
  /// **'Наука'**
  String get categoryScience;

  /// No description provided for @coursesFilterBookmarked.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get coursesFilterBookmarked;

  /// No description provided for @coursesResetFilters.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить фильтры'**
  String get coursesResetFilters;

  /// No description provided for @coursesLoadMore.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить ещё'**
  String get coursesLoadMore;

  /// No description provided for @coursesBookmarkAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в закладки'**
  String get coursesBookmarkAdd;

  /// No description provided for @coursesBookmarkRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из закладок'**
  String get coursesBookmarkRemove;

  /// No description provided for @coursesBookmarkedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Курс добавлен в закладки'**
  String get coursesBookmarkedSuccess;

  /// No description provided for @coursesUnbookmarkedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Курс удалён из закладок'**
  String get coursesUnbookmarkedSuccess;

  /// No description provided for @walletTopUpBannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить баланс'**
  String get walletTopUpBannerTitle;

  /// No description provided for @walletTopUpButton.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить'**
  String get walletTopUpButton;

  /// No description provided for @courseShareAction.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get courseShareAction;

  /// No description provided for @courseShareSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться курсом'**
  String get courseShareSheetTitle;

  /// No description provided for @courseShareCopyButton.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать описание'**
  String get courseShareCopyButton;

  /// No description provided for @courseShareCopied.
  ///
  /// In ru, this message translates to:
  /// **'Описание курса скопировано'**
  String get courseShareCopied;

  /// No description provided for @courseProgressTitle.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс курса'**
  String get courseProgressTitle;

  /// No description provided for @courseProgressLessonsRatio.
  ///
  /// In ru, this message translates to:
  /// **'{completed} из {total} уроков'**
  String courseProgressLessonsRatio(int completed, int total);

  /// No description provided for @courseTabAbout.
  ///
  /// In ru, this message translates to:
  /// **'О курсе'**
  String get courseTabAbout;

  /// No description provided for @courseTabLessons.
  ///
  /// In ru, this message translates to:
  /// **'Занятия'**
  String get courseTabLessons;

  /// No description provided for @courseTabReviews.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get courseTabReviews;

  /// No description provided for @courseStartButton.
  ///
  /// In ru, this message translates to:
  /// **'Начать курс'**
  String get courseStartButton;

  /// No description provided for @courseContinueButton.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить курс'**
  String get courseContinueButton;

  /// No description provided for @courseAboutDescriptionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Описание курса'**
  String get courseAboutDescriptionTitle;

  /// No description provided for @courseAboutNoDescription.
  ///
  /// In ru, this message translates to:
  /// **'Автор пока не добавил подробное описание.'**
  String get courseAboutNoDescription;

  /// No description provided for @courseAboutTagsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Теги'**
  String get courseAboutTagsTitle;

  /// No description provided for @courseAboutDetailsTitle.
  ///
  /// In ru, this message translates to:
  /// **'О программе'**
  String get courseAboutDetailsTitle;

  /// No description provided for @courseEnrolledStudents.
  ///
  /// In ru, this message translates to:
  /// **'{count} уч.'**
  String courseEnrolledStudents(int count);

  /// No description provided for @courseOtherLessonsModule.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительные занятия'**
  String get courseOtherLessonsModule;

  /// No description provided for @lessonTypeTheory.
  ///
  /// In ru, this message translates to:
  /// **'Теория'**
  String get lessonTypeTheory;

  /// No description provided for @lessonTypePractice.
  ///
  /// In ru, this message translates to:
  /// **'Практика'**
  String get lessonTypePractice;

  /// No description provided for @lessonTypeQuiz.
  ///
  /// In ru, this message translates to:
  /// **'Квиз'**
  String get lessonTypeQuiz;

  /// No description provided for @courseEnrolledSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Вы успешно записались на курс!'**
  String get courseEnrolledSuccess;

  /// No description provided for @courseOfflineSavedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Курс сохранён для работы оффлайн'**
  String get courseOfflineSavedSuccess;

  /// No description provided for @courseOfflineRemovedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Курс удалён из оффлайн-памяти'**
  String get courseOfflineRemovedSuccess;

  /// No description provided for @courseReviewSubmittedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Отзыв опубликован!'**
  String get courseReviewSubmittedSuccess;

  /// No description provided for @courseReviewDeletedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Ваш отзыв удалён'**
  String get courseReviewDeletedSuccess;

  /// No description provided for @lessonStepProgress.
  ///
  /// In ru, this message translates to:
  /// **'Занятие {current} из {total}'**
  String lessonStepProgress(int current, int total);

  /// No description provided for @lessonEmptyContentTitle.
  ///
  /// In ru, this message translates to:
  /// **'В этом уроке пока нет материалов'**
  String get lessonEmptyContentTitle;

  /// No description provided for @lessonExamplesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Примеры'**
  String get lessonExamplesTitle;

  /// No description provided for @lessonExampleDefaultTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пример'**
  String get lessonExampleDefaultTitle;

  /// No description provided for @lessonCopyCodeTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Копировать код'**
  String get lessonCopyCodeTooltip;

  /// No description provided for @lessonCodeCopied.
  ///
  /// In ru, this message translates to:
  /// **'Код скопирован'**
  String get lessonCodeCopied;

  /// No description provided for @lessonMatchingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сопоставление пар'**
  String get lessonMatchingTitle;

  /// No description provided for @lessonMatchingInstruction.
  ///
  /// In ru, this message translates to:
  /// **'Соотнесите каждый термин с его определением'**
  String get lessonMatchingInstruction;

  /// No description provided for @lessonMatchingWrongFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Некоторые пары соединены неверно'**
  String get lessonMatchingWrongFeedback;

  /// No description provided for @lessonQuizTypeMatching.
  ///
  /// In ru, this message translates to:
  /// **'Сопоставление пар'**
  String get lessonQuizTypeMatching;

  /// No description provided for @lessonQuizTypeSelfCheck.
  ///
  /// In ru, this message translates to:
  /// **'Свободный ответ (самопроверка)'**
  String get lessonQuizTypeSelfCheck;

  /// No description provided for @lessonSelfCheckHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите ответ своими словами…'**
  String get lessonSelfCheckHint;

  /// No description provided for @lessonShowReferenceAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Показать эталонный ответ'**
  String get lessonShowReferenceAnswer;

  /// No description provided for @lessonReferenceAnswerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Эталонный ответ'**
  String get lessonReferenceAnswerLabel;

  /// No description provided for @lessonYourAnswerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ответ'**
  String get lessonYourAnswerLabel;

  /// No description provided for @lessonSelfCheckPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Сравните свой ответ с эталоном:'**
  String get lessonSelfCheckPrompt;

  /// No description provided for @lessonSelfCheckCorrectBtn.
  ///
  /// In ru, this message translates to:
  /// **'Я ответил верно'**
  String get lessonSelfCheckCorrectBtn;

  /// No description provided for @lessonSelfCheckWrongBtn.
  ///
  /// In ru, this message translates to:
  /// **'Была ошибка'**
  String get lessonSelfCheckWrongBtn;

  /// No description provided for @courseCompletedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Курс завершён!'**
  String get courseCompletedTitle;

  /// No description provided for @courseCompletedSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Отличная работа! Вы прошли курс «{title}»'**
  String courseCompletedSubtitle(String title);

  /// No description provided for @lessonAccuracyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Точность'**
  String get lessonAccuracyLabel;

  /// No description provided for @lessonCorrectAnswersCount.
  ///
  /// In ru, this message translates to:
  /// **'{score} из {maxScore}'**
  String lessonCorrectAnswersCount(int score, int maxScore);

  /// No description provided for @lessonCorrectAnswersSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Верных ответов'**
  String get lessonCorrectAnswersSubtitle;

  /// No description provided for @lessonTheoryCompletedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Теория изучена'**
  String get lessonTheoryCompletedLabel;

  /// No description provided for @lessonTimeSpentSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Время прохождения'**
  String get lessonTimeSpentSubtitle;

  /// No description provided for @lessonYourRewardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваша награда'**
  String get lessonYourRewardTitle;

  /// No description provided for @lessonCoinsTengeEarned.
  ///
  /// In ru, this message translates to:
  /// **'+{coins} ₸'**
  String lessonCoinsTengeEarned(int coins);

  /// No description provided for @lessonStreakBonusLabel.
  ///
  /// In ru, this message translates to:
  /// **'Бонус серии +{coins} ₸'**
  String lessonStreakBonusLabel(int coins);

  /// No description provided for @lessonRepeatNoCoinsNote.
  ///
  /// In ru, this message translates to:
  /// **'Повтор урока'**
  String get lessonRepeatNoCoinsNote;

  /// No description provided for @lessonLevelUpBadge.
  ///
  /// In ru, this message translates to:
  /// **'Новый уровень!'**
  String get lessonLevelUpBadge;

  /// No description provided for @lessonUnlockedBadgeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Значок «{title}»'**
  String lessonUnlockedBadgeLabel(String title);

  /// No description provided for @lessonStatsSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get lessonStatsSectionTitle;

  /// No description provided for @lessonCurrentStreakLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текущая серия'**
  String get lessonCurrentStreakLabel;

  /// No description provided for @lessonCourseProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс курса'**
  String get lessonCourseProgressLabel;

  /// No description provided for @lessonNextLessonButton.
  ///
  /// In ru, this message translates to:
  /// **'Следующий урок'**
  String get lessonNextLessonButton;

  /// No description provided for @lessonToCourseButton.
  ///
  /// In ru, this message translates to:
  /// **'К курсу'**
  String get lessonToCourseButton;

  /// No description provided for @lessonPracticeMistakesButton.
  ///
  /// In ru, this message translates to:
  /// **'Работа над ошибками ({count})'**
  String lessonPracticeMistakesButton(int count);

  /// No description provided for @mistakesPreviousAnswerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ваш прошлый ответ: {answer}'**
  String mistakesPreviousAnswerLabel(String answer);

  /// No description provided for @mistakesRepeatCountBadge.
  ///
  /// In ru, this message translates to:
  /// **'×{count}'**
  String mistakesRepeatCountBadge(int count);

  /// No description provided for @categoryGeneral.
  ///
  /// In ru, this message translates to:
  /// **'Общее'**
  String get categoryGeneral;

  /// No description provided for @aiGenHeroSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Опишите тему: ИИ соберёт микро-курс с теорией, примерами и заданиями'**
  String get aiGenHeroSubtitle;

  /// No description provided for @aiGenGoalsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Цели обучения'**
  String get aiGenGoalsLabel;

  /// No description provided for @aiGenGoalsMultiHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно несколько'**
  String get aiGenGoalsMultiHint;

  /// No description provided for @aiGoalUnderstandTopic.
  ///
  /// In ru, this message translates to:
  /// **'Разобраться в теме'**
  String get aiGoalUnderstandTopic;

  /// No description provided for @aiGoalPractice.
  ///
  /// In ru, this message translates to:
  /// **'Больше практики'**
  String get aiGoalPractice;

  /// No description provided for @aiGoalExamPrep.
  ///
  /// In ru, this message translates to:
  /// **'Подготовка к экзамену'**
  String get aiGoalExamPrep;

  /// No description provided for @aiGoalVocabulary.
  ///
  /// In ru, this message translates to:
  /// **'Термины и словарь'**
  String get aiGoalVocabulary;

  /// No description provided for @aiGenDurationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Длительность'**
  String get aiGenDurationLabel;

  /// No description provided for @aiGenFormatLabel.
  ///
  /// In ru, this message translates to:
  /// **'Формат'**
  String get aiGenFormatLabel;

  /// No description provided for @aiGenFormatValue.
  ///
  /// In ru, this message translates to:
  /// **'{count} мини-уроков + тесты'**
  String aiGenFormatValue(int count);

  /// No description provided for @aiGenExtraSection.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительные настройки и файл'**
  String get aiGenExtraSection;

  /// No description provided for @aiGenAttachFile.
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить конспект (.txt, .md, .csv)'**
  String get aiGenAttachFile;

  /// No description provided for @aiGenCostLabel.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость генерации'**
  String get aiGenCostLabel;

  /// No description provided for @aiGenBalanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ваш баланс'**
  String get aiGenBalanceLabel;

  /// No description provided for @aiGenInsufficientCoins.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно монет: нужно ₸{cost}, на балансе ₸{balance}'**
  String aiGenInsufficientCoins(int cost, int balance);

  /// No description provided for @aiGenTopUpAction.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить'**
  String get aiGenTopUpAction;

  /// No description provided for @aiGenPrivateNote.
  ///
  /// In ru, this message translates to:
  /// **'Курс сохранится как личный, опубликовать его можно позже'**
  String get aiGenPrivateNote;

  /// No description provided for @aiGenStepAnalyze.
  ///
  /// In ru, this message translates to:
  /// **'Анализируем тему'**
  String get aiGenStepAnalyze;

  /// No description provided for @aiGenStepStructure.
  ///
  /// In ru, this message translates to:
  /// **'Подбираем структуру курса'**
  String get aiGenStepStructure;

  /// No description provided for @aiGenStepMaterials.
  ///
  /// In ru, this message translates to:
  /// **'Создаём материалы и примеры'**
  String get aiGenStepMaterials;

  /// No description provided for @aiGenStepQuiz.
  ///
  /// In ru, this message translates to:
  /// **'Готовим задания и мини-тест'**
  String get aiGenStepQuiz;

  /// No description provided for @aiGenGeneratingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создаём ваш курс…'**
  String get aiGenGeneratingTitle;

  /// No description provided for @aiGenGeneratingSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Обычно это занимает 15–40 секунд'**
  String get aiGenGeneratingSubtitle;

  /// No description provided for @aiGenErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось создать курс'**
  String get aiGenErrorTitle;

  /// No description provided for @aiGenSaveErrorHint.
  ///
  /// In ru, this message translates to:
  /// **'Курс сгенерирован, но не удалось сохранить его на сервере. Попробуйте сохранить ещё раз.'**
  String get aiGenSaveErrorHint;

  /// No description provided for @builderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Конструктор курса'**
  String get builderTitle;

  /// No description provided for @builderDefaultModuleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Основной модуль'**
  String get builderDefaultModuleTitle;

  /// No description provided for @builderUntitledCourse.
  ///
  /// In ru, this message translates to:
  /// **'Новый курс без названия'**
  String get builderUntitledCourse;

  /// No description provided for @builderTabStructure.
  ///
  /// In ru, this message translates to:
  /// **'Структура'**
  String get builderTabStructure;

  /// No description provided for @builderTabSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get builderTabSettings;

  /// No description provided for @builderTabPreview.
  ///
  /// In ru, this message translates to:
  /// **'Превью'**
  String get builderTabPreview;

  /// No description provided for @builderSaveDraft.
  ///
  /// In ru, this message translates to:
  /// **'Черновик'**
  String get builderSaveDraft;

  /// No description provided for @builderPublish.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать'**
  String get builderPublish;

  /// No description provided for @builderSaveChanges.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get builderSaveChanges;

  /// No description provided for @builderDraftSaved.
  ///
  /// In ru, this message translates to:
  /// **'Черновик курса сохранён'**
  String get builderDraftSaved;

  /// No description provided for @builderChangesSaved.
  ///
  /// In ru, this message translates to:
  /// **'Изменения курса сохранены'**
  String get builderChangesSaved;

  /// No description provided for @builderPublished.
  ///
  /// In ru, this message translates to:
  /// **'Курс опубликован!'**
  String get builderPublished;

  /// No description provided for @builderErrTitleTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Введите название курса (минимум 2 символа)'**
  String get builderErrTitleTooShort;

  /// No description provided for @builderErrNoLessons.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте хотя бы один урок перед публикацией'**
  String get builderErrNoLessons;

  /// No description provided for @builderErrSave.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить курс'**
  String get builderErrSave;

  /// No description provided for @builderModuleNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название модуля'**
  String get builderModuleNameLabel;

  /// No description provided for @builderAddModule.
  ///
  /// In ru, this message translates to:
  /// **'Добавить модуль'**
  String get builderAddModule;

  /// No description provided for @builderNewModuleDefault.
  ///
  /// In ru, this message translates to:
  /// **'Модуль {number}'**
  String builderNewModuleDefault(int number);

  /// No description provided for @builderModuleRename.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать модуль'**
  String get builderModuleRename;

  /// No description provided for @builderMoveUp.
  ///
  /// In ru, this message translates to:
  /// **'Переместить выше'**
  String get builderMoveUp;

  /// No description provided for @builderMoveDown.
  ///
  /// In ru, this message translates to:
  /// **'Переместить ниже'**
  String get builderMoveDown;

  /// No description provided for @builderDeleteModuleConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить модуль «{title}» вместе со всеми его уроками?'**
  String builderDeleteModuleConfirm(String title);

  /// No description provided for @builderDeleteLessonConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить урок «{title}»?'**
  String builderDeleteLessonConfirm(String title);

  /// No description provided for @builderLessonMoveTo.
  ///
  /// In ru, this message translates to:
  /// **'Перенести в модуль'**
  String get builderLessonMoveTo;

  /// No description provided for @builderDiscardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти без сохранения?'**
  String get builderDiscardTitle;

  /// No description provided for @builderDiscardMessage.
  ///
  /// In ru, this message translates to:
  /// **'Несохранённые изменения в курсе будут потеряны.'**
  String get builderDiscardMessage;

  /// No description provided for @builderDiscardConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get builderDiscardConfirm;

  /// No description provided for @builderKeepEditing.
  ///
  /// In ru, this message translates to:
  /// **'Остаться'**
  String get builderKeepEditing;

  /// No description provided for @builderEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет модулей'**
  String get builderEmptyTitle;

  /// No description provided for @builderEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте первый модуль и добавьте в него микро-уроки'**
  String get builderEmptySubtitle;

  /// No description provided for @builderModulesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Программа курса'**
  String get builderModulesTitle;

  /// No description provided for @builderModuleNoLessons.
  ///
  /// In ru, this message translates to:
  /// **'В этом модуле пока нет уроков'**
  String get builderModuleNoLessons;

  /// No description provided for @builderCoverLabel.
  ///
  /// In ru, this message translates to:
  /// **'Обложка курса'**
  String get builderCoverLabel;

  /// No description provided for @builderPublicHint.
  ///
  /// In ru, this message translates to:
  /// **'Курс будет виден другим пользователям в каталоге'**
  String get builderPublicHint;

  /// No description provided for @builderStatusDraft.
  ///
  /// In ru, this message translates to:
  /// **'Черновик'**
  String get builderStatusDraft;

  /// No description provided for @builderStatusPublished.
  ///
  /// In ru, this message translates to:
  /// **'Опубликован'**
  String get builderStatusPublished;

  /// No description provided for @lessonBlockExample.
  ///
  /// In ru, this message translates to:
  /// **'Пример кода / разбор'**
  String get lessonBlockExample;

  /// No description provided for @lessonBlockKeyTerm.
  ///
  /// In ru, this message translates to:
  /// **'Ключевой термин'**
  String get lessonBlockKeyTerm;

  /// No description provided for @lessonExampleTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок примера'**
  String get lessonExampleTitleLabel;

  /// No description provided for @lessonExampleLanguageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык (например, python, dart)'**
  String get lessonExampleLanguageLabel;

  /// No description provided for @lessonExampleCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код или фрагмент'**
  String get lessonExampleCodeLabel;

  /// No description provided for @lessonExampleExplanationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пояснение'**
  String get lessonExampleExplanationLabel;

  /// No description provided for @lessonBlockOptionsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} вар.'**
  String lessonBlockOptionsCount(int count);

  /// No description provided for @lessonBlockPairsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} пар'**
  String lessonBlockPairsCount(int count);

  /// No description provided for @lessonEditorTypeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тип урока'**
  String get lessonEditorTypeLabel;

  /// No description provided for @lessonEditorContentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Теория (Markdown)'**
  String get lessonEditorContentTitle;

  /// No description provided for @lessonToolbarCode.
  ///
  /// In ru, this message translates to:
  /// **'Блок кода'**
  String get lessonToolbarCode;

  /// No description provided for @lessonToolbarList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get lessonToolbarList;

  /// No description provided for @lessonEditorTheoryHint.
  ///
  /// In ru, this message translates to:
  /// **'Кратко объясните тему урока (на 3–5 минут чтения)…'**
  String get lessonEditorTheoryHint;

  /// No description provided for @lessonEditorImagesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Иллюстрации'**
  String get lessonEditorImagesTitle;

  /// No description provided for @lessonEditorBlocksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Задания, примеры и термины'**
  String get lessonEditorBlocksTitle;

  /// No description provided for @lessonEditorNoBlocks.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте тесты, пары, свободный ответ, примеры или термины'**
  String get lessonEditorNoBlocks;

  /// No description provided for @lessonEditorAddBlock.
  ///
  /// In ru, this message translates to:
  /// **'Добавить блок'**
  String get lessonEditorAddBlock;

  /// No description provided for @lessonEditorSaveLesson.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить урок'**
  String get lessonEditorSaveLesson;

  /// No description provided for @taskEditorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактор задания'**
  String get taskEditorTitle;

  /// No description provided for @taskTypeQuiz.
  ///
  /// In ru, this message translates to:
  /// **'Квиз'**
  String get taskTypeQuiz;

  /// No description provided for @taskTypeMatching.
  ///
  /// In ru, this message translates to:
  /// **'Соответствие'**
  String get taskTypeMatching;

  /// No description provided for @taskTypeFreeAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Свободный ответ'**
  String get taskTypeFreeAnswer;

  /// No description provided for @taskQuestionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст вопроса'**
  String get taskQuestionLabel;

  /// No description provided for @taskInstructionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Инструкция задания'**
  String get taskInstructionLabel;

  /// No description provided for @taskMultipleCorrectSwitch.
  ///
  /// In ru, this message translates to:
  /// **'Несколько правильных ответов'**
  String get taskMultipleCorrectSwitch;

  /// No description provided for @taskMarkCorrectTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Отметить правильным'**
  String get taskMarkCorrectTooltip;

  /// No description provided for @taskOptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариант {number}'**
  String taskOptionLabel(int number);

  /// No description provided for @taskAddOption.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вариант'**
  String get taskAddOption;

  /// No description provided for @taskPairLeftLabel.
  ///
  /// In ru, this message translates to:
  /// **'Слева (термин)'**
  String get taskPairLeftLabel;

  /// No description provided for @taskPairRightLabel.
  ///
  /// In ru, this message translates to:
  /// **'Справа (пара)'**
  String get taskPairRightLabel;

  /// No description provided for @taskAddPair.
  ///
  /// In ru, this message translates to:
  /// **'Добавить пару'**
  String get taskAddPair;

  /// No description provided for @taskReferenceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Эталонный ответ'**
  String get taskReferenceLabel;

  /// No description provided for @taskAutoCheckSwitch.
  ///
  /// In ru, this message translates to:
  /// **'Автопроверка точного совпадения'**
  String get taskAutoCheckSwitch;

  /// No description provided for @taskAutoCheckHint.
  ///
  /// In ru, this message translates to:
  /// **'Без этого ученик сравнивает ответ сам (самопроверка)'**
  String get taskAutoCheckHint;

  /// No description provided for @taskErrQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Введите текст вопроса (минимум 2 символа)'**
  String get taskErrQuestion;

  /// No description provided for @taskErrOptions.
  ///
  /// In ru, this message translates to:
  /// **'Заполните минимум 2 варианта ответа'**
  String get taskErrOptions;

  /// No description provided for @taskErrCorrect.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте хотя бы один правильный вариант'**
  String get taskErrCorrect;

  /// No description provided for @taskErrPairs.
  ///
  /// In ru, this message translates to:
  /// **'Заполните минимум 2 пары для сопоставления'**
  String get taskErrPairs;

  /// No description provided for @taskErrReference.
  ///
  /// In ru, this message translates to:
  /// **'Введите эталонный ответ'**
  String get taskErrReference;

  /// No description provided for @quizletHubTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карточки и папки'**
  String get quizletHubTitle;

  /// No description provided for @quizletFilterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get quizletFilterAll;

  /// No description provided for @quizletFilterDecks.
  ///
  /// In ru, this message translates to:
  /// **'Колоды'**
  String get quizletFilterDecks;

  /// No description provided for @quizletFilterFolders.
  ///
  /// In ru, this message translates to:
  /// **'Папки'**
  String get quizletFilterFolders;

  /// No description provided for @quizletDecksSection.
  ///
  /// In ru, this message translates to:
  /// **'Колоды карточек'**
  String get quizletDecksSection;

  /// No description provided for @quizletFoldersSection.
  ///
  /// In ru, this message translates to:
  /// **'Папки'**
  String get quizletFoldersSection;

  /// No description provided for @quizletSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск колод и папок…'**
  String get quizletSearchHint;

  /// No description provided for @quizletCreateDeckManual.
  ///
  /// In ru, this message translates to:
  /// **'Создать колоду'**
  String get quizletCreateDeckManual;

  /// No description provided for @quizletCreateDeckImport.
  ///
  /// In ru, this message translates to:
  /// **'Умный импорт'**
  String get quizletCreateDeckImport;

  /// No description provided for @quizletCreateFolderAction.
  ///
  /// In ru, this message translates to:
  /// **'Новая папка'**
  String get quizletCreateFolderAction;

  /// No description provided for @quizletEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Колод и папок пока нет'**
  String get quizletEmptyTitle;

  /// No description provided for @quizletEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте колоду вручную, импортируйте список слов или соберите папку'**
  String get quizletEmptySubtitle;

  /// No description provided for @quizletDeleteDeckConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить колоду «{title}» со всеми карточками?'**
  String quizletDeleteDeckConfirm(String title);

  /// No description provided for @quizletDeleteFolderConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить папку «{title}»?'**
  String quizletDeleteFolderConfirm(String title);

  /// No description provided for @quizletFolderColorLabel.
  ///
  /// In ru, this message translates to:
  /// **'Цвет папки'**
  String get quizletFolderColorLabel;

  /// No description provided for @quizletFolderIconLabel.
  ///
  /// In ru, this message translates to:
  /// **'Иконка'**
  String get quizletFolderIconLabel;

  /// No description provided for @quizletEditFolderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать папку'**
  String get quizletEditFolderTitle;

  /// No description provided for @moduleEditDeckAction.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать колоду'**
  String get moduleEditDeckAction;

  /// No description provided for @moduleDeleteDeckAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить колоду'**
  String get moduleDeleteDeckAction;

  /// No description provided for @moduleEditTermTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать карточку'**
  String get moduleEditTermTitle;

  /// No description provided for @moduleDeleteTermConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить карточку «{term}»?'**
  String moduleDeleteTermConfirm(String term);

  /// No description provided for @moduleSearchTermsHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по терминам…'**
  String get moduleSearchTermsHint;

  /// No description provided for @moduleFilterAllMastery.
  ///
  /// In ru, this message translates to:
  /// **'Все статусы'**
  String get moduleFilterAllMastery;

  /// No description provided for @moduleTermImageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Изображение карточки (необязательно)'**
  String get moduleTermImageLabel;

  /// No description provided for @moduleModeFlashcardsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Повторение терминов'**
  String get moduleModeFlashcardsSubtitle;

  /// No description provided for @moduleModeLearnSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Адаптивный режим'**
  String get moduleModeLearnSubtitle;

  /// No description provided for @moduleModeMatchSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Соотнеси термины и значения'**
  String get moduleModeMatchSubtitle;

  /// No description provided for @moduleModeTestSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверь свои знания'**
  String get moduleModeTestSubtitle;

  /// No description provided for @moduleOfflineCachedBadge.
  ///
  /// In ru, this message translates to:
  /// **'Из кэша'**
  String get moduleOfflineCachedBadge;

  /// No description provided for @deckBuilderCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая колода'**
  String get deckBuilderCreateTitle;

  /// No description provided for @deckBuilderEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Конструктор колоды'**
  String get deckBuilderEditTitle;

  /// No description provided for @deckBuilderFolderLabel.
  ///
  /// In ru, this message translates to:
  /// **'Папка (необязательно)'**
  String get deckBuilderFolderLabel;

  /// No description provided for @deckBuilderNoFolder.
  ///
  /// In ru, this message translates to:
  /// **'Без папки'**
  String get deckBuilderNoFolder;

  /// No description provided for @deckBuilderCardsSection.
  ///
  /// In ru, this message translates to:
  /// **'Карточки ({count})'**
  String deckBuilderCardsSection(int count);

  /// No description provided for @deckBuilderCardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Карточка {number}'**
  String deckBuilderCardNumber(int number);

  /// No description provided for @deckBuilderAddCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карточку'**
  String get deckBuilderAddCard;

  /// No description provided for @deckBuilderSwapSides.
  ///
  /// In ru, this message translates to:
  /// **'Поменять местами'**
  String get deckBuilderSwapSides;

  /// No description provided for @deckBuilderSaveCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать колоду'**
  String get deckBuilderSaveCreate;

  /// No description provided for @deckBuilderSaveUpdate.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get deckBuilderSaveUpdate;

  /// No description provided for @deckBuilderErrTitleRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название колоды'**
  String get deckBuilderErrTitleRequired;

  /// No description provided for @deckBuilderErrAtLeastOneCard.
  ///
  /// In ru, this message translates to:
  /// **'Заполните хотя бы одну карточку (термин и определение)'**
  String get deckBuilderErrAtLeastOneCard;

  /// No description provided for @deckBuilderSavedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Колода сохранена'**
  String get deckBuilderSavedSuccess;

  /// No description provided for @smartImportPickFile.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать .txt / .csv'**
  String get smartImportPickFile;

  /// No description provided for @smartImportSelectedFile.
  ///
  /// In ru, this message translates to:
  /// **'Файл: {name}'**
  String smartImportSelectedFile(String name);

  /// No description provided for @smartImportCleanupSwitch.
  ///
  /// In ru, this message translates to:
  /// **'Умная очистка строк'**
  String get smartImportCleanupSwitch;

  /// No description provided for @smartImportCleanupHint.
  ///
  /// In ru, this message translates to:
  /// **'Убирает нумерацию, лишние пробелы и автоопределяет тире/табы'**
  String get smartImportCleanupHint;

  /// No description provided for @smartImportPresetsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые разделители'**
  String get smartImportPresetsLabel;

  /// No description provided for @smartImportPresetTab.
  ///
  /// In ru, this message translates to:
  /// **'Tab'**
  String get smartImportPresetTab;

  /// No description provided for @smartImportCreateModuleButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать колоду ({count})'**
  String smartImportCreateModuleButton(int count);

  /// No description provided for @smartImportDeckSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Параметры новой колоды'**
  String get smartImportDeckSettingsTitle;

  /// No description provided for @studySwipeHint.
  ///
  /// In ru, this message translates to:
  /// **'Свайп влево: повторить · вправо: знаю'**
  String get studySwipeHint;

  /// No description provided for @studyRepeatAction.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get studyRepeatAction;

  /// No description provided for @studySwitchToTyping.
  ///
  /// In ru, this message translates to:
  /// **'Ввести ответ вручную'**
  String get studySwitchToTyping;

  /// No description provided for @studySwitchToOptions.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из вариантов'**
  String get studySwitchToOptions;

  /// No description provided for @studySwapFrontBack.
  ///
  /// In ru, this message translates to:
  /// **'Поменять сторону карточек'**
  String get studySwapFrontBack;

  /// No description provided for @studyMatchPairsProgress.
  ///
  /// In ru, this message translates to:
  /// **'Найдено пар: {matched} из {total}'**
  String studyMatchPairsProgress(int matched, int total);

  /// No description provided for @studyMatchTimerLabel.
  ///
  /// In ru, this message translates to:
  /// **'{seconds} с'**
  String studyMatchTimerLabel(int seconds);

  /// No description provided for @studyTestQuestionOf.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {current} из {total}'**
  String studyTestQuestionOf(int current, int total);

  /// No description provided for @studyTestTrueFalsePrompt.
  ///
  /// In ru, this message translates to:
  /// **'Верно ли соответствие?'**
  String get studyTestTrueFalsePrompt;

  /// No description provided for @studyTestTrue.
  ///
  /// In ru, this message translates to:
  /// **'Верно'**
  String get studyTestTrue;

  /// No description provided for @studyTestFalse.
  ///
  /// In ru, this message translates to:
  /// **'Неверно'**
  String get studyTestFalse;

  /// No description provided for @studyTestSubmitButton.
  ///
  /// In ru, this message translates to:
  /// **'Проверить тест'**
  String get studyTestSubmitButton;

  /// No description provided for @studyTestAnsweredProgress.
  ///
  /// In ru, this message translates to:
  /// **'Отвечено: {answered} из {total}'**
  String studyTestAnsweredProgress(int answered, int total);

  /// No description provided for @studyTestReviewMistakes.
  ///
  /// In ru, this message translates to:
  /// **'Ошибки в тесте'**
  String get studyTestReviewMistakes;

  /// No description provided for @studyAccuracyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Точность: {percent}%'**
  String studyAccuracyLabel(int percent);

  /// No description provided for @studyRestartSession.
  ///
  /// In ru, this message translates to:
  /// **'Пройти ещё раз'**
  String get studyRestartSession;

  /// No description provided for @studyHardTermsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сложные термины ({count})'**
  String studyHardTermsTitle(int count);

  /// No description provided for @studyOfflineQueuedNote.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено офлайн, синхронизируется при подключении'**
  String get studyOfflineQueuedNote;

  /// No description provided for @folderTabModules.
  ///
  /// In ru, this message translates to:
  /// **'Модули ({count})'**
  String folderTabModules(int count);

  /// No description provided for @folderTabTerms.
  ///
  /// In ru, this message translates to:
  /// **'Термины ({count})'**
  String folderTabTerms(int count);

  /// No description provided for @folderCreateModuleButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать модуль'**
  String get folderCreateModuleButton;

  /// No description provided for @quizletCreateSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get quizletCreateSheetTitle;

  /// No description provided for @studyMatchMatchedFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Пара найдена!'**
  String get studyMatchMatchedFeedback;

  /// No description provided for @studyMatchMismatchFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Не совпадает, попробуйте ещё раз'**
  String get studyMatchMismatchFeedback;

  /// No description provided for @studyStatLearnedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Выучено'**
  String get studyStatLearnedLabel;

  /// No description provided for @studyStatMistakesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ошибок'**
  String get studyStatMistakesLabel;

  /// No description provided for @deckBuilderVisibilityHint.
  ///
  /// In ru, this message translates to:
  /// **'Колода будет видна другим пользователям'**
  String get deckBuilderVisibilityHint;

  /// No description provided for @profileLevelFull.
  ///
  /// In ru, this message translates to:
  /// **'Уровень {level}'**
  String profileLevelFull(int level);

  /// No description provided for @profileStreakSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Серия'**
  String get profileStreakSubtitle;

  /// No description provided for @profileActivityCalendarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get profileActivityCalendarTitle;

  /// No description provided for @profileActivityCalendarSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Активность'**
  String get profileActivityCalendarSubtitle;

  /// No description provided for @profileDetailedStatsAction.
  ///
  /// In ru, this message translates to:
  /// **'Подробнее'**
  String get profileDetailedStatsAction;

  /// No description provided for @profileStatCourses.
  ///
  /// In ru, this message translates to:
  /// **'Курсов'**
  String get profileStatCourses;

  /// No description provided for @profileStatStudyTime.
  ///
  /// In ru, this message translates to:
  /// **'В обучении'**
  String get profileStatStudyTime;

  /// No description provided for @profileStatAvgScore.
  ///
  /// In ru, this message translates to:
  /// **'Средний балл'**
  String get profileStatAvgScore;

  /// No description provided for @profileLearningStatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика обучения'**
  String get profileLearningStatsTitle;

  /// No description provided for @profileCompletedCoursesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пройдено курсов'**
  String get profileCompletedCoursesLabel;

  /// No description provided for @profileMasteredWordsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Изучено слов'**
  String get profileMasteredWordsLabel;

  /// No description provided for @profileLessonsCompletedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Уроков завершено'**
  String get profileLessonsCompletedLabel;

  /// No description provided for @profileStudyTimeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время обучения'**
  String get profileStudyTimeLabel;

  /// No description provided for @profileDurationHoursMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{hours} ч {minutes} мин'**
  String profileDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @profileDurationMinutesOnly.
  ///
  /// In ru, this message translates to:
  /// **'{minutes} мин'**
  String profileDurationMinutesOnly(int minutes);

  /// No description provided for @profileCourseProgressTitle.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс по курсам'**
  String get profileCourseProgressTitle;

  /// No description provided for @profileSeeAllAction.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть все'**
  String get profileSeeAllAction;

  /// No description provided for @profileShowLessAction.
  ///
  /// In ru, this message translates to:
  /// **'Свернуть'**
  String get profileShowLessAction;

  /// No description provided for @profileAchievementsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Достижения'**
  String get profileAchievementsTitle;

  /// No description provided for @profileAllAchievementsAction.
  ///
  /// In ru, this message translates to:
  /// **'Все достижения'**
  String get profileAllAchievementsAction;

  /// No description provided for @profileAchievementsProgress.
  ///
  /// In ru, this message translates to:
  /// **'{unlocked} из {total}'**
  String profileAchievementsProgress(int unlocked, int total);

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Профиль обновлён'**
  String get profileUpdatedSuccess;

  /// No description provided for @profileAvatarSectionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фото профиля'**
  String get profileAvatarSectionLabel;

  /// No description provided for @profileGuestBannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Гостевой аккаунт'**
  String get profileGuestBannerTitle;

  /// No description provided for @profileGuestBannerSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Привяжите почту, чтобы сохранить прогресс и достижения'**
  String get profileGuestBannerSubtitle;

  /// No description provided for @profileGuestUpgradeAction.
  ///
  /// In ru, this message translates to:
  /// **'Привязать'**
  String get profileGuestUpgradeAction;

  /// No description provided for @profileQuickSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые настройки'**
  String get profileQuickSettingsTitle;

  /// No description provided for @profileAllSettingsAction.
  ///
  /// In ru, this message translates to:
  /// **'Все настройки'**
  String get profileAllSettingsAction;

  /// No description provided for @achFirstCourseTitle.
  ///
  /// In ru, this message translates to:
  /// **'Первый курс'**
  String get achFirstCourseTitle;

  /// No description provided for @achFirstCourseDesc.
  ///
  /// In ru, this message translates to:
  /// **'Завершите свой первый курс'**
  String get achFirstCourseDesc;

  /// No description provided for @achStreak7Title.
  ///
  /// In ru, this message translates to:
  /// **'Серия 7 дней'**
  String get achStreak7Title;

  /// No description provided for @achStreak7Desc.
  ///
  /// In ru, this message translates to:
  /// **'Учитесь 7 дней подряд'**
  String get achStreak7Desc;

  /// No description provided for @achCourses5Title.
  ///
  /// In ru, this message translates to:
  /// **'5 курсов'**
  String get achCourses5Title;

  /// No description provided for @achCourses5Desc.
  ///
  /// In ru, this message translates to:
  /// **'Пройдите 5 курсов'**
  String get achCourses5Desc;

  /// No description provided for @achLessons50Title.
  ///
  /// In ru, this message translates to:
  /// **'50 уроков'**
  String get achLessons50Title;

  /// No description provided for @achLessons50Desc.
  ///
  /// In ru, this message translates to:
  /// **'Завершите 50 пятиминутных уроков'**
  String get achLessons50Desc;

  /// No description provided for @achWords1000Title.
  ///
  /// In ru, this message translates to:
  /// **'1000 слов'**
  String get achWords1000Title;

  /// No description provided for @achWords1000Desc.
  ///
  /// In ru, this message translates to:
  /// **'Выучите 1000 терминов в карточках'**
  String get achWords1000Desc;

  /// No description provided for @achMistakesFixerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мастер работы над ошибками'**
  String get achMistakesFixerTitle;

  /// No description provided for @achMistakesFixerDesc.
  ///
  /// In ru, this message translates to:
  /// **'Исправьте 10 ошибок'**
  String get achMistakesFixerDesc;

  /// No description provided for @activityTitle.
  ///
  /// In ru, this message translates to:
  /// **'Активность'**
  String get activityTitle;

  /// No description provided for @activityTabCalendar.
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get activityTabCalendar;

  /// No description provided for @activityTabStats.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get activityTabStats;

  /// No description provided for @activityCurrentStreakLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текущая серия'**
  String get activityCurrentStreakLabel;

  /// No description provided for @activityPeriodWeek.
  ///
  /// In ru, this message translates to:
  /// **'За 7 дней'**
  String get activityPeriodWeek;

  /// No description provided for @activityPeriodMonth.
  ///
  /// In ru, this message translates to:
  /// **'За 30 дней'**
  String get activityPeriodMonth;

  /// No description provided for @activityPeriodYear.
  ///
  /// In ru, this message translates to:
  /// **'За год'**
  String get activityPeriodYear;

  /// No description provided for @activityNoActivityOnDay.
  ///
  /// In ru, this message translates to:
  /// **'В этот день занятий не было'**
  String get activityNoActivityOnDay;

  /// No description provided for @activityDaySummary.
  ///
  /// In ru, this message translates to:
  /// **'{date} · {lessons} ур. · {cards} карт. · {minutes} мин · +{xp} XP'**
  String activityDaySummary(
    String date,
    int lessons,
    int cards,
    int minutes,
    int xp,
  );

  /// No description provided for @activityChartTitle.
  ///
  /// In ru, this message translates to:
  /// **'График активности'**
  String get activityChartTitle;

  /// No description provided for @activityMinutesUnit.
  ///
  /// In ru, this message translates to:
  /// **'мин'**
  String get activityMinutesUnit;

  /// No description provided for @activityWeekdayMon.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get activityWeekdayMon;

  /// No description provided for @activityWeekdayTue.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get activityWeekdayTue;

  /// No description provided for @activityWeekdayWed.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get activityWeekdayWed;

  /// No description provided for @activityWeekdayThu.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get activityWeekdayThu;

  /// No description provided for @activityWeekdayFri.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get activityWeekdayFri;

  /// No description provided for @activityWeekdaySat.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get activityWeekdaySat;

  /// No description provided for @activityWeekdaySun.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get activityWeekdaySun;

  /// No description provided for @activityMonthJan.
  ///
  /// In ru, this message translates to:
  /// **'Январь'**
  String get activityMonthJan;

  /// No description provided for @activityMonthFeb.
  ///
  /// In ru, this message translates to:
  /// **'Февраль'**
  String get activityMonthFeb;

  /// No description provided for @activityMonthMar.
  ///
  /// In ru, this message translates to:
  /// **'Март'**
  String get activityMonthMar;

  /// No description provided for @activityMonthApr.
  ///
  /// In ru, this message translates to:
  /// **'Апрель'**
  String get activityMonthApr;

  /// No description provided for @activityMonthMay.
  ///
  /// In ru, this message translates to:
  /// **'Май'**
  String get activityMonthMay;

  /// No description provided for @activityMonthJun.
  ///
  /// In ru, this message translates to:
  /// **'Июнь'**
  String get activityMonthJun;

  /// No description provided for @activityMonthJul.
  ///
  /// In ru, this message translates to:
  /// **'Июль'**
  String get activityMonthJul;

  /// No description provided for @activityMonthAug.
  ///
  /// In ru, this message translates to:
  /// **'Август'**
  String get activityMonthAug;

  /// No description provided for @activityMonthSep.
  ///
  /// In ru, this message translates to:
  /// **'Сентябрь'**
  String get activityMonthSep;

  /// No description provided for @activityMonthOct.
  ///
  /// In ru, this message translates to:
  /// **'Октябрь'**
  String get activityMonthOct;

  /// No description provided for @activityMonthNov.
  ///
  /// In ru, this message translates to:
  /// **'Ноябрь'**
  String get activityMonthNov;

  /// No description provided for @activityMonthDec.
  ///
  /// In ru, this message translates to:
  /// **'Декабрь'**
  String get activityMonthDec;

  /// No description provided for @walletBuyCoinsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Купить монеты'**
  String get walletBuyCoinsTitle;

  /// No description provided for @walletBuyCoinsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Внутренняя валюта для генерации курсов, разблокировки модулей и других возможностей.'**
  String get walletBuyCoinsSubtitle;

  /// No description provided for @walletBuyAction.
  ///
  /// In ru, this message translates to:
  /// **'Купить'**
  String get walletBuyAction;

  /// No description provided for @walletPopularBadge.
  ///
  /// In ru, this message translates to:
  /// **'Популярно'**
  String get walletPopularBadge;

  /// No description provided for @walletCoinsAmount.
  ///
  /// In ru, this message translates to:
  /// **'{coins} монет'**
  String walletCoinsAmount(int coins);

  /// No description provided for @walletPackSubtitle100.
  ///
  /// In ru, this message translates to:
  /// **'Для старта'**
  String get walletPackSubtitle100;

  /// No description provided for @walletPackSubtitle300.
  ///
  /// In ru, this message translates to:
  /// **'Выгодный набор'**
  String get walletPackSubtitle300;

  /// No description provided for @walletPackSubtitle600.
  ///
  /// In ru, this message translates to:
  /// **'Больше возможностей'**
  String get walletPackSubtitle600;

  /// No description provided for @walletPackSubtitle1200.
  ///
  /// In ru, this message translates to:
  /// **'Для активного обучения'**
  String get walletPackSubtitle1200;

  /// No description provided for @walletPackSubtitle2500.
  ///
  /// In ru, this message translates to:
  /// **'Максимальная выгода'**
  String get walletPackSubtitle2500;

  /// No description provided for @settingsSyncSection.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация и кэш'**
  String get settingsSyncSection;

  /// No description provided for @settingsConnectionOnline.
  ///
  /// In ru, this message translates to:
  /// **'В сети'**
  String get settingsConnectionOnline;

  /// No description provided for @settingsConnectionOffline.
  ///
  /// In ru, this message translates to:
  /// **'Нет сети'**
  String get settingsConnectionOffline;

  /// No description provided for @settingsCachedSummary.
  ///
  /// In ru, this message translates to:
  /// **'Курсов в кэше: {courses} · Модулей: {modules}'**
  String settingsCachedSummary(int courses, int modules);

  /// No description provided for @settingsPendingSyncCount.
  ///
  /// In ru, this message translates to:
  /// **'Ожидают синхронизации: {count}'**
  String settingsPendingSyncCount(int count);

  /// No description provided for @settingsAllSyncedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Все данные синхронизированы'**
  String get settingsAllSyncedLabel;

  /// No description provided for @settingsSyncNowButton.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизировать'**
  String get settingsSyncNowButton;

  /// No description provided for @settingsClearCacheButton.
  ///
  /// In ru, this message translates to:
  /// **'Очистить кэш'**
  String get settingsClearCacheButton;

  /// No description provided for @settingsClearCacheTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить офлайн-кэш?'**
  String get settingsClearCacheTitle;

  /// No description provided for @settingsClearCacheMessage.
  ///
  /// In ru, this message translates to:
  /// **'Скачанные курсы и кэш карточек будут удалены с устройства. Неотправленные результаты сохранятся.'**
  String get settingsClearCacheMessage;

  /// No description provided for @settingsCacheClearedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн-кэш очищен'**
  String get settingsCacheClearedSuccess;

  /// No description provided for @settingsSyncCompletedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация завершена'**
  String get settingsSyncCompletedSuccess;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutDescription.
  ///
  /// In ru, this message translates to:
  /// **'MicroStep: приложение для микрообучения с 5-минутными уроками, ИИ-курсами и карточками терминов.'**
  String get settingsAboutDescription;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Версия {version}'**
  String settingsVersionLabel(String version);

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In ru, this message translates to:
  /// **'Локальная сессия и офлайн-кэш на этом устройстве будут очищены.'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logoutConfirmButton;

  /// No description provided for @settingsGuestUpgradeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить гостевой аккаунт'**
  String get settingsGuestUpgradeTitle;

  /// No description provided for @settingsGuestUpgradeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Укажите почту и данные для входа, чтобы перенести прогресс в постоянный аккаунт.'**
  String get settingsGuestUpgradeSubtitle;

  /// No description provided for @settingsEmailBoundSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Почта успешно привязана'**
  String get settingsEmailBoundSuccess;

  /// No description provided for @authLoginHeading.
  ///
  /// In ru, this message translates to:
  /// **'Войти в аккаунт'**
  String get authLoginHeading;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Продолжай обучение и отслеживай свой прогресс'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterHeading.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get authRegisterHeading;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Присоединяйся и начни учиться уже сегодня'**
  String get authRegisterSubtitle;

  /// No description provided for @authInvalidEmailFormat.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный адрес почты'**
  String get authInvalidEmailFormat;

  /// No description provided for @authPasswordResetHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите email для получения кода восстановления, затем задайте новый пароль.'**
  String get authPasswordResetHint;

  /// No description provided for @authTermsNotice.
  ///
  /// In ru, this message translates to:
  /// **'Создавая аккаунт, вы принимаете условия использования MicroStep.'**
  String get authTermsNotice;

  /// No description provided for @studyOverrideCorrectAction.
  ///
  /// In ru, this message translates to:
  /// **'Я ответил правильно'**
  String get studyOverrideCorrectAction;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navCards.
  ///
  /// In ru, this message translates to:
  /// **'Карточки'**
  String get navCards;

  /// No description provided for @homeDailySummaryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сводка дня'**
  String get homeDailySummaryTitle;

  /// No description provided for @homeActivityChartHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите для подробной статистики'**
  String get homeActivityChartHint;

  /// No description provided for @homeRecommendedCoursesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Курсы для вас'**
  String get homeRecommendedCoursesTitle;

  /// No description provided for @homeAllCoursesAction.
  ///
  /// In ru, this message translates to:
  /// **'Все курсы'**
  String get homeAllCoursesAction;

  /// No description provided for @homeContinueEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Начните 5-минутный урок'**
  String get homeContinueEmptyTitle;

  /// No description provided for @homeContinueEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите курс из каталога или создайте свой с ИИ'**
  String get homeContinueEmptySubtitle;

  /// No description provided for @homeXpTotalLabel.
  ///
  /// In ru, this message translates to:
  /// **'{xp} XP'**
  String homeXpTotalLabel(int xp);

  /// No description provided for @coursesSegmentAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get coursesSegmentAll;

  /// No description provided for @coursesSegmentMine.
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get coursesSegmentMine;

  /// No description provided for @coursesSegmentBookmarked.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get coursesSegmentBookmarked;

  /// No description provided for @coursesCreateSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать курс'**
  String get coursesCreateSheetTitle;

  /// No description provided for @onboardingModesBadge.
  ///
  /// In ru, this message translates to:
  /// **'4 режима'**
  String get onboardingModesBadge;

  /// No description provided for @settingsAddReminder.
  ///
  /// In ru, this message translates to:
  /// **'Добавить напоминание'**
  String get settingsAddReminder;

  /// No description provided for @settingsReminderDuplicate.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание на это время уже есть'**
  String get settingsReminderDuplicate;

  /// No description provided for @homeCoursesEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Курсов пока нет'**
  String get homeCoursesEmptyTitle;

  /// No description provided for @homeCoursesEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся ваши курсы'**
  String get homeCoursesEmptySubtitle;

  /// No description provided for @authTagline.
  ///
  /// In ru, this message translates to:
  /// **'Учитесь по 5 минут в день'**
  String get authTagline;

  /// No description provided for @authGuestHint.
  ///
  /// In ru, this message translates to:
  /// **'В гостевом режиме можно смотреть каталог, но нельзя проходить курсы'**
  String get authGuestHint;

  /// No description provided for @guestModeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Гостевой режим'**
  String get guestModeTitle;

  /// No description provided for @guestBannerHomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы начать обучение'**
  String get guestBannerHomeTitle;

  /// No description provided for @guestBannerHomeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте прогресс, серию дней и получайте награды'**
  String get guestBannerHomeSubtitle;

  /// No description provided for @guestCourseBlockedNotice.
  ///
  /// In ru, this message translates to:
  /// **'В гостевом режиме нельзя проходить курсы'**
  String get guestCourseBlockedNotice;

  /// No description provided for @guestSignInToStart.
  ///
  /// In ru, this message translates to:
  /// **'Войти, чтобы начать'**
  String get guestSignInToStart;

  /// No description provided for @guestSignInToSaveProgress.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы сохранять прогресс'**
  String get guestSignInToSaveProgress;

  /// No description provided for @guestProfileDescription.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт, чтобы сохранять прогресс, серию дней, XP и монеты ₸'**
  String get guestProfileDescription;

  /// No description provided for @guestSettingsDescription.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт, чтобы проходить курсы и сохранять прогресс в облаке'**
  String get guestSettingsDescription;

  /// No description provided for @guestAvailableAfterLogin.
  ///
  /// In ru, this message translates to:
  /// **'Доступно после входа'**
  String get guestAvailableAfterLogin;

  /// No description provided for @guestAuthPromptTitle.
  ///
  /// In ru, this message translates to:
  /// **'Требуется вход в аккаунт'**
  String get guestAuthPromptTitle;

  /// No description provided for @guestAuthPromptBody.
  ///
  /// In ru, this message translates to:
  /// **'Войдите или зарегистрируйтесь, чтобы проходить курсы, сохранять прогресс и создавать материалы.'**
  String get guestAuthPromptBody;

  /// No description provided for @coursesCreateButtonShort.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get coursesCreateButtonShort;

  /// No description provided for @foldersCreateButtonShort.
  ///
  /// In ru, this message translates to:
  /// **'Папка'**
  String get foldersCreateButtonShort;

  /// No description provided for @foldersTabExplore.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get foldersTabExplore;

  /// No description provided for @foldersMistakesBanner.
  ///
  /// In ru, this message translates to:
  /// **'Работа над ошибками • {count} терминов'**
  String foldersMistakesBanner(int count);

  /// No description provided for @moduleWordsImportAction.
  ///
  /// In ru, this message translates to:
  /// **'Слова / Импорт'**
  String get moduleWordsImportAction;

  /// No description provided for @moduleStudyAction.
  ///
  /// In ru, this message translates to:
  /// **'Учить модуль'**
  String get moduleStudyAction;

  /// No description provided for @moduleAllWordsCount.
  ///
  /// In ru, this message translates to:
  /// **'Все слова ({count})'**
  String moduleAllWordsCount(int count);

  /// No description provided for @moduleFavoritesCount.
  ///
  /// In ru, this message translates to:
  /// **'★ Избранные ({count})'**
  String moduleFavoritesCount(int count);

  /// No description provided for @mistakesRepeatRemaining.
  ///
  /// In ru, this message translates to:
  /// **'Повторить оставшиеся'**
  String get mistakesRepeatRemaining;

  /// No description provided for @settingsLearningSection.
  ///
  /// In ru, this message translates to:
  /// **'Обучение'**
  String get settingsLearningSection;

  /// No description provided for @settingsThemeRowLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsThemeRowLabel;

  /// No description provided for @settingsThemeAutoShort.
  ///
  /// In ru, this message translates to:
  /// **'Авто'**
  String get settingsThemeAutoShort;

  /// No description provided for @settingsLanguageRowLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguageRowLabel;

  /// No description provided for @profileXpToNextLevel.
  ///
  /// In ru, this message translates to:
  /// **'Ещё {xp} XP до уровня {level}'**
  String profileXpToNextLevel(int xp, int level);

  /// No description provided for @courseBuyAndStart.
  ///
  /// In ru, this message translates to:
  /// **'Купить за {coins} ₸'**
  String courseBuyAndStart(int coins);

  /// No description provided for @battlesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Битвы'**
  String get battlesTitle;

  /// No description provided for @homeBattlesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн-викторины с живыми игроками'**
  String get homeBattlesSubtitle;

  /// No description provided for @battleJoinByCodeButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти по коду'**
  String get battleJoinByCodeButton;

  /// No description provided for @battleJoinByCodeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход по коду комнаты'**
  String get battleJoinByCodeTitle;

  /// No description provided for @battleJoinRoomAction.
  ///
  /// In ru, this message translates to:
  /// **'Войти в комнату'**
  String get battleJoinRoomAction;

  /// No description provided for @battleRoomCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код комнаты'**
  String get battleRoomCodeLabel;

  /// No description provided for @battleRoomCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'4 цифры'**
  String get battleRoomCodeHint;

  /// No description provided for @battleRefreshTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Обновить список'**
  String get battleRefreshTooltip;

  /// No description provided for @battleTabOpenRooms.
  ///
  /// In ru, this message translates to:
  /// **'Открытые комнаты'**
  String get battleTabOpenRooms;

  /// No description provided for @battleTabPublic.
  ///
  /// In ru, this message translates to:
  /// **'Публичные'**
  String get battleTabPublic;

  /// No description provided for @battleTabMine.
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get battleTabMine;

  /// No description provided for @battleCreateBattlefieldAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать поле'**
  String get battleCreateBattlefieldAction;

  /// No description provided for @battleOpenRoomsEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Открытых комнат пока нет'**
  String get battleOpenRoomsEmptyTitle;

  /// No description provided for @battleOpenRoomsEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Обновите список позже или создайте свою комнату из макета'**
  String get battleOpenRoomsEmptySubtitle;

  /// No description provided for @battlePublicEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Публичных полей битвы пока нет'**
  String get battlePublicEmptyTitle;

  /// No description provided for @battlePublicEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте первое поле битвы и откройте его другим игрокам'**
  String get battlePublicEmptySubtitle;

  /// No description provided for @battleMineEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет полей битвы'**
  String get battleMineEmptyTitle;

  /// No description provided for @battleMineEmptySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте макет с вопросами вручную или с помощью ИИ'**
  String get battleMineEmptySubtitle;

  /// No description provided for @battleHostLabel.
  ///
  /// In ru, this message translates to:
  /// **'Хост: {host}'**
  String battleHostLabel(String host);

  /// No description provided for @battleAuthorLabel.
  ///
  /// In ru, this message translates to:
  /// **'Автор: {author}'**
  String battleAuthorLabel(String author);

  /// No description provided for @battleOpenRoomMeta.
  ///
  /// In ru, this message translates to:
  /// **'{current} / {max} · {seconds} с · {scoring}'**
  String battleOpenRoomMeta(int current, int max, int seconds, String scoring);

  /// No description provided for @battleQuestionsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} вопр.'**
  String battleQuestionsCount(int count);

  /// No description provided for @battleSecondsShort.
  ///
  /// In ru, this message translates to:
  /// **'{seconds} с'**
  String battleSecondsShort(int seconds);

  /// No description provided for @battleScoringSpeed.
  ///
  /// In ru, this message translates to:
  /// **'Скорость'**
  String get battleScoringSpeed;

  /// No description provided for @battleScoringFixed.
  ///
  /// In ru, this message translates to:
  /// **'Фикс'**
  String get battleScoringFixed;

  /// No description provided for @battleVisibilityPublic.
  ///
  /// In ru, this message translates to:
  /// **'Публичная'**
  String get battleVisibilityPublic;

  /// No description provided for @battleVisibilityCode.
  ///
  /// In ru, this message translates to:
  /// **'По коду'**
  String get battleVisibilityCode;

  /// No description provided for @battleDifficultyMixed.
  ///
  /// In ru, this message translates to:
  /// **'Смешанная'**
  String get battleDifficultyMixed;

  /// No description provided for @battleDifficultyEasy.
  ///
  /// In ru, this message translates to:
  /// **'Лёгкий'**
  String get battleDifficultyEasy;

  /// No description provided for @battleDifficultyMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средний'**
  String get battleDifficultyMedium;

  /// No description provided for @battleDifficultyHard.
  ///
  /// In ru, this message translates to:
  /// **'Сложный'**
  String get battleDifficultyHard;

  /// No description provided for @battleOfflineTitle.
  ///
  /// In ru, this message translates to:
  /// **'Требуется подключение к интернету'**
  String get battleOfflineTitle;

  /// No description provided for @battleOfflineSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн-битвы проходят только с живыми игроками в реальном времени.'**
  String get battleOfflineSubtitle;

  /// No description provided for @battlefieldDetailTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поле битвы'**
  String get battlefieldDetailTitle;

  /// No description provided for @battlePublicRoomToggle.
  ///
  /// In ru, this message translates to:
  /// **'Публичная комната'**
  String get battlePublicRoomToggle;

  /// No description provided for @battlePublicRoomHintOn.
  ///
  /// In ru, this message translates to:
  /// **'Комната появится в списке открытых комнат'**
  String get battlePublicRoomHintOn;

  /// No description provided for @battlePublicRoomHintOff.
  ///
  /// In ru, this message translates to:
  /// **'Вход только по 4-значному коду'**
  String get battlePublicRoomHintOff;

  /// No description provided for @battleCreateRoomButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать комнату'**
  String get battleCreateRoomButton;

  /// No description provided for @battleDetailMetaLine.
  ///
  /// In ru, this message translates to:
  /// **'{questions} вопр. · ответ {answerSec} с · выбор {pickSec} с · {scoring}'**
  String battleDetailMetaLine(
    int questions,
    int answerSec,
    int pickSec,
    String scoring,
  );

  /// No description provided for @battleDetailMaxQuestions.
  ///
  /// In ru, this message translates to:
  /// **'раундов до {maxQuestions}'**
  String battleDetailMaxQuestions(int maxQuestions);

  /// No description provided for @battleDeleteConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить поле битвы?'**
  String get battleDeleteConfirmTitle;

  /// No description provided for @battleDeleteConfirmMessage.
  ///
  /// In ru, this message translates to:
  /// **'Макет и его вопросы будут удалены без возможности восстановления.'**
  String get battleDeleteConfirmMessage;

  /// No description provided for @battleDeletedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Поле битвы удалено'**
  String get battleDeletedSuccess;

  /// No description provided for @battleMoreActionsTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Действия'**
  String get battleMoreActionsTooltip;

  /// No description provided for @battleEditorCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новое поле битвы'**
  String get battleEditorCreateTitle;

  /// No description provided for @battleEditorEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать поле'**
  String get battleEditorEditTitle;

  /// No description provided for @battleEditorTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название поля битвы'**
  String get battleEditorTitleLabel;

  /// No description provided for @battleEditorTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: Основы SQL'**
  String get battleEditorTitleHint;

  /// No description provided for @battleEditorDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание (необязательно)'**
  String get battleEditorDescriptionLabel;

  /// No description provided for @battleEditorSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки матча'**
  String get battleEditorSettingsTitle;

  /// No description provided for @battleEditorAnswerTimeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время на ответ'**
  String get battleEditorAnswerTimeLabel;

  /// No description provided for @battleEditorPickTimeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время на выбор вопроса'**
  String get battleEditorPickTimeLabel;

  /// No description provided for @battleEditorScoringLabel.
  ///
  /// In ru, this message translates to:
  /// **'Подсчёт очков'**
  String get battleEditorScoringLabel;

  /// No description provided for @battleEditorVisibilityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Видимость макета'**
  String get battleEditorVisibilityLabel;

  /// No description provided for @battleEditorMaxQuestionsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Макс. вопросов в матче (необязательно)'**
  String get battleEditorMaxQuestionsLabel;

  /// No description provided for @battleEditorMaxQuestionsHint.
  ///
  /// In ru, this message translates to:
  /// **'Оставьте пустым для всех вопросов (3..100)'**
  String get battleEditorMaxQuestionsHint;

  /// No description provided for @battleEditorQuestionsHeader.
  ///
  /// In ru, this message translates to:
  /// **'Вопросы ({count})'**
  String battleEditorQuestionsHeader(int count);

  /// No description provided for @battleEditorQuestionNumber.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}'**
  String battleEditorQuestionNumber(int number);

  /// No description provided for @battleEditorQuestionTextLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст вопроса'**
  String get battleEditorQuestionTextLabel;

  /// No description provided for @battleEditorPickerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Метка карточки (необязательно)'**
  String get battleEditorPickerLabel;

  /// No description provided for @battleEditorPickerLabelHint.
  ///
  /// In ru, this message translates to:
  /// **'Короткая подсказка темы без спойлера'**
  String get battleEditorPickerLabelHint;

  /// No description provided for @battleEditorOptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариант {number}'**
  String battleEditorOptionLabel(int number);

  /// No description provided for @battleEditorMarkCorrectTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Отметить как верный ответ'**
  String get battleEditorMarkCorrectTooltip;

  /// No description provided for @battleEditorRemoveOptionTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Удалить вариант'**
  String get battleEditorRemoveOptionTooltip;

  /// No description provided for @battleEditorRemoveQuestionTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Удалить вопрос'**
  String get battleEditorRemoveQuestionTooltip;

  /// No description provided for @battleEditorAddOption.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вариант'**
  String get battleEditorAddOption;

  /// No description provided for @battleEditorAddQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вопрос'**
  String get battleEditorAddQuestion;

  /// No description provided for @battleEditorCreateSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Создать поле'**
  String get battleEditorCreateSubmit;

  /// No description provided for @battleEditorSaveSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get battleEditorSaveSubmit;

  /// No description provided for @battleEditorSavedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Поле битвы сохранено'**
  String get battleEditorSavedSuccess;

  /// No description provided for @battleCounterCharsWords.
  ///
  /// In ru, this message translates to:
  /// **'{chars}/{maxChars} симв. · {words}/{maxWords} слов'**
  String battleCounterCharsWords(
    int chars,
    int maxChars,
    int words,
    int maxWords,
  );

  /// No description provided for @battleAiGenerateButton.
  ///
  /// In ru, this message translates to:
  /// **'Сгенерировать с ИИ'**
  String get battleAiGenerateButton;

  /// No description provided for @battleAiSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'ИИ-генерация вопросов'**
  String get battleAiSheetTitle;

  /// No description provided for @battleAiBalanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Баланс: {balance}'**
  String battleAiBalanceLabel(int balance);

  /// No description provided for @battleAiTopicLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема вопросов'**
  String get battleAiTopicLabel;

  /// No description provided for @battleAiTopicHint.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 3 символа'**
  String get battleAiTopicHint;

  /// No description provided for @battleAiDescLabel.
  ///
  /// In ru, this message translates to:
  /// **'Уточнение (необязательно)'**
  String get battleAiDescLabel;

  /// No description provided for @battleAiQuestionCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Количество вопросов: {count}'**
  String battleAiQuestionCountLabel(int count);

  /// No description provided for @battleAiOptionsCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариантов на вопрос'**
  String get battleAiOptionsCountLabel;

  /// No description provided for @battleAiDifficultyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сложность'**
  String get battleAiDifficultyLabel;

  /// No description provided for @battleAiConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Сгенерировать · {cost}'**
  String battleAiConfirmButton(int cost);

  /// No description provided for @battleAiGeneratingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Генерация...'**
  String get battleAiGeneratingLabel;

  /// No description provided for @battleAiQuestionsAdded.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено вопросов: {count}'**
  String battleAiQuestionsAdded(int count);

  /// No description provided for @battleConnectingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Подключение к комнате...'**
  String get battleConnectingLabel;

  /// No description provided for @battleTapToCopyCode.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы скопировать код'**
  String get battleTapToCopyCode;

  /// No description provided for @battleCodeCopied.
  ///
  /// In ru, this message translates to:
  /// **'Код комнаты скопирован'**
  String get battleCodeCopied;

  /// No description provided for @battleTtlRemaining.
  ///
  /// In ru, this message translates to:
  /// **'осталось {minutes} мин'**
  String battleTtlRemaining(int minutes);

  /// No description provided for @battleParticipantsHeader.
  ///
  /// In ru, this message translates to:
  /// **'Участники ({current} / {max})'**
  String battleParticipantsHeader(int current, int max);

  /// No description provided for @battleYouLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get battleYouLabel;

  /// No description provided for @battleHostBadge.
  ///
  /// In ru, this message translates to:
  /// **'Хост'**
  String get battleHostBadge;

  /// No description provided for @battleStartMatchButton.
  ///
  /// In ru, this message translates to:
  /// **'Начать игру'**
  String get battleStartMatchButton;

  /// No description provided for @battleNeedTwoPlayersHint.
  ///
  /// In ru, this message translates to:
  /// **'Для старта нужно минимум 2 игрока'**
  String get battleNeedTwoPlayersHint;

  /// No description provided for @battleWaitingForHost.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание старта от хоста'**
  String get battleWaitingForHost;

  /// No description provided for @battleGetReadyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Приготовьтесь'**
  String get battleGetReadyLabel;

  /// No description provided for @battleTotalRoundsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Раундов: {total}'**
  String battleTotalRoundsLabel(int total);

  /// No description provided for @battleRoundProgress.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {current} из {total}'**
  String battleRoundProgress(int current, int total);

  /// No description provided for @battleAnsweredProgress.
  ///
  /// In ru, this message translates to:
  /// **'Ответили {answered}/{total}'**
  String battleAnsweredProgress(int answered, int total);

  /// No description provided for @battleScoreCompact.
  ///
  /// In ru, this message translates to:
  /// **'{score} очк.'**
  String battleScoreCompact(int score);

  /// No description provided for @battleRoundPointsEarned.
  ///
  /// In ru, this message translates to:
  /// **'Верно! +{points} очк.'**
  String battleRoundPointsEarned(int points);

  /// No description provided for @battleRoundWrongAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Неверный ответ'**
  String get battleRoundWrongAnswer;

  /// No description provided for @battleRoundNoAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло'**
  String get battleRoundNoAnswer;

  /// No description provided for @battlePickNextTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите следующий вопрос'**
  String get battlePickNextTitle;

  /// No description provided for @battleCardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос #{number}'**
  String battleCardNumber(int number);

  /// No description provided for @battleOtherPlayerPicking.
  ///
  /// In ru, this message translates to:
  /// **'Игрок {name} выбирает следующий вопрос'**
  String battleOtherPlayerPicking(String name);

  /// No description provided for @battleMatchFinishedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Итоги битвы'**
  String get battleMatchFinishedTitle;

  /// No description provided for @battleWinnerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Победитель: {names}'**
  String battleWinnerLabel(String names);

  /// No description provided for @battleCorrectCount.
  ///
  /// In ru, this message translates to:
  /// **'Верно: {correct} из {total}'**
  String battleCorrectCount(int correct, int total);

  /// No description provided for @battleRematchButton.
  ///
  /// In ru, this message translates to:
  /// **'Реванш'**
  String get battleRematchButton;

  /// No description provided for @battleExitButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get battleExitButton;

  /// No description provided for @battleWaitingForRematchHint.
  ///
  /// In ru, this message translates to:
  /// **'Хост может запустить реванш'**
  String get battleWaitingForRematchHint;

  /// No description provided for @battleLeaveMatchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Покинуть матч?'**
  String get battleLeaveMatchTitle;

  /// No description provided for @battleLeaveMatchMessage.
  ///
  /// In ru, this message translates to:
  /// **'Если выйти сейчас, матч завершится для всех участников.'**
  String get battleLeaveMatchMessage;

  /// No description provided for @battleLeaveConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из матча'**
  String get battleLeaveConfirmButton;

  /// No description provided for @battleMatchCancelledPlayerLeft.
  ///
  /// In ru, this message translates to:
  /// **'Матч отменён: игрок {name} покинул комнату'**
  String battleMatchCancelledPlayerLeft(String name);

  /// No description provided for @battleMatchCancelledGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Матч был отменён'**
  String get battleMatchCancelledGeneric;

  /// No description provided for @battleConnectionLostMatch.
  ///
  /// In ru, this message translates to:
  /// **'Соединение с комнатой прервано. Матч остановлен.'**
  String get battleConnectionLostMatch;

  /// No description provided for @battleErrInsufficientBalance.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно монет для генерации'**
  String get battleErrInsufficientBalance;

  /// No description provided for @battleErrAiRateLimited.
  ///
  /// In ru, this message translates to:
  /// **'Подождите несколько секунд перед следующим запросом'**
  String get battleErrAiRateLimited;

  /// No description provided for @battleErrAiBusy.
  ///
  /// In ru, this message translates to:
  /// **'Генерация уже выполняется, дождитесь результата'**
  String get battleErrAiBusy;

  /// No description provided for @battleErrAiGenerationFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сгенерировать вопросы. Монеты возвращены.'**
  String get battleErrAiGenerationFailed;

  /// No description provided for @battleErrAiUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'ИИ-генерация сейчас недоступна'**
  String get battleErrAiUnavailable;

  /// No description provided for @battleErrAiTopicTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Тема должна содержать минимум 3 символа'**
  String get battleErrAiTopicTooShort;

  /// No description provided for @battleErrAiTopicTooLong.
  ///
  /// In ru, this message translates to:
  /// **'Тема не должна превышать 150 символов'**
  String get battleErrAiTopicTooLong;

  /// No description provided for @battleErrRoomNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Комната с таким кодом не найдена'**
  String get battleErrRoomNotFound;

  /// No description provided for @battleErrRoomExpired.
  ///
  /// In ru, this message translates to:
  /// **'Время жизни комнаты истекло'**
  String get battleErrRoomExpired;

  /// No description provided for @battleErrMatchStarted.
  ///
  /// In ru, this message translates to:
  /// **'Матч в этой комнате уже начался'**
  String get battleErrMatchStarted;

  /// No description provided for @battleErrRoomFull.
  ///
  /// In ru, this message translates to:
  /// **'В комнате больше нет свободных мест'**
  String get battleErrRoomFull;

  /// No description provided for @battleErrBattlefieldNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Поле битвы не найдено'**
  String get battleErrBattlefieldNotFound;

  /// No description provided for @battleErrForbidden.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно прав для этого действия'**
  String get battleErrForbidden;

  /// No description provided for @battleErrUnauthorized.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт, чтобы продолжить'**
  String get battleErrUnauthorized;

  /// No description provided for @battleErrAuthExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла или недействительна. Войдите в аккаунт снова.'**
  String get battleErrAuthExpired;

  /// No description provided for @battleErrNotEnoughQuestions.
  ///
  /// In ru, this message translates to:
  /// **'В поле битвы должно быть минимум 3 вопроса'**
  String get battleErrNotEnoughQuestions;

  /// No description provided for @battleErrNotEnoughPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Нужно минимум 2 игрока для старта'**
  String get battleErrNotEnoughPlayers;

  /// No description provided for @battleErrNotHost.
  ///
  /// In ru, this message translates to:
  /// **'Это действие доступно только хосту'**
  String get battleErrNotHost;

  /// No description provided for @battleErrAlreadyAnswered.
  ///
  /// In ru, this message translates to:
  /// **'Ответ на этот вопрос уже отправлен'**
  String get battleErrAlreadyAnswered;

  /// No description provided for @battleErrGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить запрос. Попробуйте снова.'**
  String get battleErrGeneric;

  /// No description provided for @battleValTitleRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название поля битвы'**
  String get battleValTitleRequired;

  /// No description provided for @battleValMaxQuestionsRange.
  ///
  /// In ru, this message translates to:
  /// **'Лимит вопросов должен быть от 3 до 100'**
  String get battleValMaxQuestionsRange;

  /// No description provided for @battleValQuestionTextEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: введите текст вопроса'**
  String battleValQuestionTextEmpty(int number);

  /// No description provided for @battleValQuestionTextLimit.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: превышен лимит (350 симв. / 50 слов)'**
  String battleValQuestionTextLimit(int number);

  /// No description provided for @battleValPickerLabelLimit.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: метка длиннее 25 симв. или 3 слов'**
  String battleValPickerLabelLimit(int number);

  /// No description provided for @battleValOptionEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: заполните все варианты ответа'**
  String battleValOptionEmpty(int number);

  /// No description provided for @battleValOptionLimit.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: вариант превышает 400 симв. / 50 слов'**
  String battleValOptionLimit(int number);

  /// No description provided for @battleValOptionsDuplicate.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос {number}: варианты ответа не должны повторяться'**
  String battleValOptionsDuplicate(int number);

  /// No description provided for @accountSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Данные аккаунта'**
  String get accountSettingsTitle;

  /// No description provided for @accountPersonalInfoSection.
  ///
  /// In ru, this message translates to:
  /// **'Личные данные'**
  String get accountPersonalInfoSection;

  /// No description provided for @accountSecuritySection.
  ///
  /// In ru, this message translates to:
  /// **'Безопасность и пароль'**
  String get accountSecuritySection;

  /// No description provided for @accountPasswordSectionSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите текущий пароль и задайте новый для защиты аккаунта'**
  String get accountPasswordSectionSubtitle;

  /// No description provided for @accountEmailOptionalLabel.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта (необязательно)'**
  String get accountEmailOptionalLabel;

  /// No description provided for @accountCurrentPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текущий пароль'**
  String get accountCurrentPasswordLabel;

  /// No description provided for @accountSaveProfileButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить данные'**
  String get accountSaveProfileButton;

  /// No description provided for @accountChangePasswordButton.
  ///
  /// In ru, this message translates to:
  /// **'Изменить пароль'**
  String get accountChangePasswordButton;

  /// No description provided for @accountPasswordChangedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Пароль успешно изменён'**
  String get accountPasswordChangedSuccess;

  /// No description provided for @accountPasswordSameAsCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль должен отличаться от текущего'**
  String get accountPasswordSameAsCurrent;

  /// No description provided for @accountUsernameTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 3 символа'**
  String get accountUsernameTooShort;

  /// No description provided for @lessonEditorVideoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Видео к уроку'**
  String get lessonEditorVideoTitle;

  /// No description provided for @lessonVideoUrlLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка на видео (необязательно)'**
  String get lessonVideoUrlLabel;

  /// No description provided for @lessonVideoUrlHint.
  ///
  /// In ru, this message translates to:
  /// **'https://youtube.com/watch?v=...'**
  String get lessonVideoUrlHint;

  /// No description provided for @lessonVideoInvalidUrl.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректную ссылку (http:// или https://)'**
  String get lessonVideoInvalidUrl;

  /// No description provided for @lessonWatchVideoButton.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть видео'**
  String get lessonWatchVideoButton;

  /// No description provided for @lessonVideoCopyLinkTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ссылку'**
  String get lessonVideoCopyLinkTooltip;

  /// No description provided for @lessonVideoLinkCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка на видео скопирована'**
  String get lessonVideoLinkCopied;

  /// No description provided for @lessonVideoOpenError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть ссылку на видео'**
  String get lessonVideoOpenError;

  /// No description provided for @lessonVideoBadge.
  ///
  /// In ru, this message translates to:
  /// **'Видео'**
  String get lessonVideoBadge;

  /// No description provided for @lessonContentOrVideoRequired.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте текст теории или ссылку на видео'**
  String get lessonContentOrVideoRequired;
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
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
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
