// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get holidayTitle => 'Викторины на каждый день';

  @override
  String get holidaySubtitle => 'Выбирайте тему. Играйте короткими раундами.';

  @override
  String roundLabel(int number) {
    return 'Раунд $number';
  }

  @override
  String get allQuestions => 'Все вопросы';

  @override
  String get nextRound => 'Следующий раунд';

  @override
  String roundQuestions(int count) {
    return '$count вопросов';
  }

  @override
  String get browseQuizzes => 'Все викторины';

  @override
  String get searchQuizzes => 'Поиск по названию, описанию или категории';

  @override
  String get difficultyEasy => 'Легко';

  @override
  String get difficultyMedium => 'Средне';

  @override
  String get difficultyHard => 'Сложно';

  @override
  String get difficultyNightmare => 'Кошмар';

  @override
  String get categories => 'Категории';

  @override
  String get catalogRoot => 'Все категории';

  @override
  String catalogInventory(int packs, int questions) {
    return 'Викторин: $packs · вопросов: $questions';
  }

  @override
  String get catalogPreview =>
      'Полная коллекция переносится. В новом API пока можно пройти только «Один дома 1 (Часть 1)».';

  @override
  String get packPending => 'Прохождение ещё не подключено';

  @override
  String get noSearchResults => 'По вашему запросу ничего не найдено.';

  @override
  String get catalogTitle => 'Каталог викторин';

  @override
  String get galleryTitle => 'Галерея публичных примеров';

  @override
  String get joinAdmissionOnly =>
      'Этот токен предназначен только для входа и не даёт прав ведущего.';

  @override
  String get yourAnswer => 'Ваш ответ';

  @override
  String get submitAnswer => 'Отправить ответ';

  @override
  String get openGallery => 'Открыть галерею';

  @override
  String get practiceUnranked => 'Тренировка без рейтинга';

  @override
  String get joinTitle => 'Присоединиться к викторине';

  @override
  String inviteToken(String token) {
    return 'Токен приглашения: $token';
  }

  @override
  String get english => 'English';

  @override
  String get russian => 'Русский';

  @override
  String get theme => 'Тема';

  @override
  String get lightTheme => 'Светлая тема';

  @override
  String get darkTheme => 'Тёмная тема';

  @override
  String get systemTheme => 'Системная тема';

  @override
  String answer(String answer) {
    return 'Ответ: $answer';
  }

  @override
  String get correctAnswerLabel => 'Правильный ответ';

  @override
  String get displayName => 'Имя';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get startQuiz => 'Начать викторину';

  @override
  String get finishQuiz => 'Завершить викторину';

  @override
  String get history => 'Мои результаты';

  @override
  String get noHistory => 'Завершённых викторин пока нет';

  @override
  String get retry => 'Повторить';

  @override
  String get loading => 'Загрузка…';

  @override
  String get submitting => 'Отправка…';

  @override
  String get finishing => 'Завершение…';

  @override
  String score(int score) {
    return 'Счёт: $score';
  }

  @override
  String questionsCount(int count) {
    return 'Вопросов: $count';
  }

  @override
  String get catalogEmpty => 'Доступных викторин пока нет.';

  @override
  String get catalogLoadError => 'Не удалось загрузить викторины.';

  @override
  String get historyLoadError => 'Не удалось загрузить историю.';

  @override
  String get resultsLoadError => 'Не удалось загрузить результаты.';

  @override
  String get journeyError => 'Не удалось продолжить.';

  @override
  String get newQuiz => 'Новая викторина';

  @override
  String get resumeAutoAdvance => 'Продолжить автоматически';

  @override
  String autoAdvanceIn(int seconds) {
    return 'Следующий через $seconds с · Пауза';
  }

  @override
  String get studyLibrary => 'Учебная библиотека';

  @override
  String get studyIntro =>
      'Разберитесь в теме через примеры и связи, затем проверьте себя.';

  @override
  String get studyRead => 'Читать материал';

  @override
  String get studyContents => 'Содержание';

  @override
  String studyPractice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса',
      many: '$count вопросов',
      few: '$count вопроса',
      one: '$count вопрос',
    );
    return 'Самопроверка · $_temp0';
  }

  @override
  String get studySources => 'Источники и дальнейшее чтение';

  @override
  String get studyObjectives => 'После изучения вы сможете';

  @override
  String get studyUnranked => 'Учебная самопроверка · без рейтинга';

  @override
  String get studyCorrect => 'Верно';

  @override
  String get studyIncorrect => 'Попробуем разобраться';

  @override
  String get studyPause => 'Остановить переход';

  @override
  String get studyContinue => 'Продолжить';

  @override
  String get studyNextSecond => 'Следующий вопрос через 1 секунду';

  @override
  String get studyComplete => 'Самопроверка завершена';

  @override
  String get studyRetry => 'Попробовать ещё раз';

  @override
  String get studyBackArticle => 'К статье';

  @override
  String get studyMissing => 'Материал не найден';

  @override
  String get studyLoadError => 'Не удалось загрузить материалы';

  @override
  String studyReadingMinutes(int minutes) {
    return '≈ $minutes мин чтения';
  }

  @override
  String studyScore(int correct, int total) {
    return '$correct из $total';
  }

  @override
  String get feedbackDeleteReport => 'Удалить отзыв?';

  @override
  String get feedbackCancel => 'Отмена';

  @override
  String get feedbackDelete => 'Удалить';

  @override
  String get feedbackReport => 'Отзыв';

  @override
  String get feedbackScreenshotUnavailable => 'Снимок недоступен';

  @override
  String get feedbackClose => 'Закрыть';

  @override
  String get feedbackAllQuizzes => 'Все викторины';

  @override
  String get feedbackReports => 'Отзывы';

  @override
  String get feedbackRefresh => 'Обновить';

  @override
  String get feedbackLogout => 'Выйти';

  @override
  String get feedbackOperatorToken => 'Токен оператора';

  @override
  String get feedbackSignIn => 'Войти';

  @override
  String get feedbackOpen => 'Открытые';

  @override
  String get feedbackResolved => 'Решённые';

  @override
  String get feedbackAll => 'Все';

  @override
  String get feedbackOperationFailedCheckTheTokenAndRetry =>
      'Операция не выполнена. Проверьте токен и повторите.';

  @override
  String get feedbackNoReports => 'Отзывов пока нет';

  @override
  String get feedbackResolve => 'Решено';

  @override
  String get feedbackReopen => 'Открыть снова';

  @override
  String get feedbackPrevious => 'Назад';

  @override
  String get feedbackNext => 'Далее';

  @override
  String get feedbackSendFeedback => 'Отправить отзыв';

  @override
  String get feedbackThankYouForYourFeedback => 'Спасибо за отзыв';

  @override
  String get feedbackFeedback => 'Обратная связь';

  @override
  String get feedbackApplicationProblem => 'Проблема приложения';

  @override
  String get feedbackQuestionProblem => 'Проблема вопроса';

  @override
  String get feedbackSuggestion => 'Предложение';

  @override
  String get feedbackComment => 'Комментарий';

  @override
  String get feedbackAttachScreenshot => 'Прикрепить снимок экрана';

  @override
  String get feedbackScreenshotIncluded =>
      'К отзыву будет приложен снимок экрана.';

  @override
  String get feedbackScreenshotUnavailableYouCanSendAComment =>
      'Снимок недоступен. Можно отправить комментарий.';

  @override
  String get feedbackCouldNotSendYourTextIsSavedPleaseRetry =>
      'Не удалось отправить. Текст сохранён — попробуйте ещё раз.';

  @override
  String get feedbackSending => 'Отправка…';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get uiTopics => 'Темы';

  @override
  String get uiAtlases => 'Атласы';

  @override
  String get uiStudy => 'Учебник';

  @override
  String get uiHistory => 'Журнал';

  @override
  String get uiAthletes => 'Спортсмены';

  @override
  String get uiNationalTeams => 'Сборные';

  @override
  String get uiClubsAndVenues => 'Клубы и арены';

  @override
  String get uiCollections => 'Подборки';

  @override
  String get uiQuickPlay => 'Быстрый старт';

  @override
  String get uiSearchResults => 'Результаты поиска';

  @override
  String get uiSearchTopicsAtlasesAndGames => 'Найти тему, атлас или квиз';

  @override
  String get uiSearchThisTopic => 'Поиск в теме';

  @override
  String get uiClear => 'Очистить';

  @override
  String get uiSportDiscipline => 'Вид спорта';

  @override
  String get uiAllDisciplines => 'Все дисциплины';

  @override
  String get uiAllTopics => 'Все темы';

  @override
  String get uiTags => 'Теги';

  @override
  String get uiPractice => 'Практика';

  @override
  String get uiTheory => 'Теория';

  @override
  String get uiSubtopic => 'Подтема';

  @override
  String get uiAllSubtopics => 'Все подтемы';

  @override
  String get uiFlags => 'Флаги';

  @override
  String get uiSongs => 'Песни';

  @override
  String get uiChildhood => 'Детство';

  @override
  String get uiChooseATopic => 'Выбрать тему';

  @override
  String get uiQuizByTags => 'Квиз по тегам';

  @override
  String get uiMore => 'Ещё';

  @override
  String get uiCatalogFilters => 'Фильтры каталога';

  @override
  String get uiSessionAndSettings => 'Сеанс и настройки';

  @override
  String get uiMap => 'Карта';

  @override
  String get uiLoadingMoreTopics => 'Загружаем остальные темы…';

  @override
  String get uiRetryLoadingMoreQuizzes => 'Загрузить остальные квизы';

  @override
  String get uiNoGamesMatchYourSearch => 'По вашему запросу игр не найдено';

  @override
  String get uiChooseAChapter => 'Выбери часть';

  @override
  String get uiNoMatches => 'Ничего не найдено';

  @override
  String get uiFindAChapter => 'Найти часть по названию';

  @override
  String get uiFullQuiz => 'Весь квиз';

  @override
  String get uiShuffle => 'Вперемешку';

  @override
  String get uiExpert => 'Эксперт';

  @override
  String get uiUnrated => 'Без оценки';

  @override
  String uiChaptersCount(int count) {
    return 'Частей: $count';
  }

  @override
  String uiQuestionsCount(int count) {
    return 'Вопросов: $count';
  }

  @override
  String get uiLanguageAndTheme => 'Язык и оформление';
}
