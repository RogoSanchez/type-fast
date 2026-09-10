// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appTitle => 'Type Fast';

  @override
  String get dialogOk => 'ОК';

  @override
  String get dialogCancel => 'Откажи';

  @override
  String get dialogRetry => 'Покушај поново';

  @override
  String get dialogClose => 'Затвори';

  @override
  String get dialogConfirm => 'Потврди';

  @override
  String get errorGeneric => 'Нешто је пошло по злу';

  @override
  String get errorNoConnection => 'Нема везе. Провери интернет.';

  @override
  String get authLoginErrorTitle => 'Пријава није успела';

  @override
  String get authLoginMissingDataTitle => 'Недостају подаци';

  @override
  String get authLoginEmptyEmailMessage => 'Унеси имејл за пријаву.';

  @override
  String get authLoginInvalidEmailTitle => 'Неисправан имејл';

  @override
  String get authLoginInvalidEmailMessage =>
      'Тај имејл није у исправном формату. Провери га.';

  @override
  String get authLoginEmptyPasswordMessage => 'Унеси лозинку.';

  @override
  String get authLoginAuthenticating => 'Пријављивање...';

  @override
  String get authLoginEmailLabel => 'Имејл';

  @override
  String get authLoginEmailHint => 'player@domain.com';

  @override
  String get authLoginPasswordLabel => 'Лозинка';

  @override
  String get authLoginPasswordHint => '••••••••';

  @override
  String get authLoginButton => 'Пријави се';

  @override
  String get authLoginGoogleButton => 'Настави са Google-ом';

  @override
  String get authLoginGuestLink => 'Играј као гост';

  @override
  String get authLoginCreateAccountLink => 'Немаш налог? Региструј се';

  @override
  String get authLoginTitle => 'Пријава';

  @override
  String get authSignUpTitle => 'Регистрација';

  @override
  String get authLoginForgotPasswordLink => 'Заборављена лозинка?';

  @override
  String get authLoginTermsPrefix => 'Наставком прихваташ';

  @override
  String get authLoginTermsLinkLabel => 'Услове коришћења';

  @override
  String get authLoginTermsAndLabel => 'и';

  @override
  String get authLoginPrivacyLinkLabel => 'Политику приватности';

  @override
  String get authForgotPasswordTitle => 'Ресетуј лозинку';

  @override
  String get authForgotPasswordSubtitle =>
      'Унеси имејл и послаћемо ти везу за ресетовање лозинке.';

  @override
  String get authForgotPasswordEmailHint => 'player@domain.com';

  @override
  String get authForgotPasswordEmptyEmailMessage => 'Унеси имејл.';

  @override
  String get authForgotPasswordInvalidEmailMessage =>
      'Тај имејл није у исправном формату.';

  @override
  String get authForgotPasswordSubmitButton => 'Пошаљи';

  @override
  String get authForgotPasswordSuccessTitle => 'Имејл послат';

  @override
  String get authForgotPasswordSuccessMessage =>
      'Провери пошту за ресетовање лозинке.';

  @override
  String get authSignUpMissingNameMessage => 'Унеси корисничко име.';

  @override
  String get authSignUpMissingDataTitle => 'Недостају подаци';

  @override
  String get authSignUpMissingEmailMessage => 'Унеси имејл.';

  @override
  String get authSignUpWeakPasswordTitle => 'Слаба лозинка';

  @override
  String get authSignUpWeakPasswordMessage =>
      'Лозинка мора имати најмање 6 карактера.';

  @override
  String get authSignUpEmptyConfirmMessage => 'Понови лозинку за потврду.';

  @override
  String get authSignUpMismatchTitle => 'Лозинке се не поклапају';

  @override
  String get authSignUpMismatchMessage =>
      'Лозинке се не поклапају. Провери их и покушај поново.';

  @override
  String get authSignUpErrorTitle => 'Грешка';

  @override
  String get authSignUpSubtitle =>
      'Изабери корисничко име и почни да се такмичиш.';

  @override
  String get authSignUpNameLabel => 'Корисничко име';

  @override
  String get authSignUpNameHint => 'Омиљено име или надимак';

  @override
  String get authSignUpEmailLabel => 'Имејл';

  @override
  String get authSignUpEmailHint => 'user@email.com';

  @override
  String get authSignUpPasswordLabel => 'Лозинка';

  @override
  String get authSignUpPasswordHint => 'најмање 6 карактера';

  @override
  String get authSignUpConfirmLabel => 'Понови лозинку';

  @override
  String get authSignUpConfirmHint => 'понови лозинку';

  @override
  String get authSignUpMismatchInlineError => 'Лозинке се не поклапају';

  @override
  String get authSignUpSubmitButton => 'Направи налог';

  @override
  String get authSignUpLoginLink => 'Већ имаш налог? Пријави се';

  @override
  String get authErrorInvalidEmail => 'Имејл није исправан.';

  @override
  String get authErrorUserDisabled => 'Налог је онемогућен.';

  @override
  String get authErrorInvalidCredentials => 'Погрешни подаци.';

  @override
  String get authErrorWrongPassword => 'Погрешна лозинка.';

  @override
  String get authErrorEmailInUse => 'Налог са тим имејлом већ постоји.';

  @override
  String get authErrorWeakPassword => 'Лозинка је преслаба.';

  @override
  String get authErrorTooManyRequests => 'Превише покушаја. Покушај касније.';

  @override
  String get authErrorNoConnection => 'Нема интернет везе.';

  @override
  String get authErrorOperationNotAllowed => 'Ова операција није дозвољена.';

  @override
  String get authErrorSignInFailed => 'Пријава није успела. Покушај поново.';

  @override
  String get authErrorGoogleNotConfigured =>
      'Пријава са Google-ом није успела: Google пријава није подешена у Firebase конзоли.';

  @override
  String get authErrorSignInFailedGoogle =>
      'Пријава са Google-ом није успела. Покушај поново.';

  @override
  String get authErrorGoogleBlocked =>
      'Нисмо могли да дођемо до Google сервера. Ако твоја мрежа блокира ове услуге, укључи VPN и покушај поново.';

  @override
  String get matchmakingHomeGreeting => 'БРЗИ КУЦАЧ';

  @override
  String matchmakingHomeGreetingHello(Object name) {
    return 'ЗДРАВО, $name!';
  }

  @override
  String get matchmakingHomeSelectMode => 'ИЗАБЕРИ РЕЖИМ';

  @override
  String get matchmakingHomeModeSprintTitle => 'Спринт';

  @override
  String get matchmakingHomeModeDuelTitle => 'Дуел';

  @override
  String get matchmakingHomeModeDuelTag => 'Преведи';

  @override
  String get matchmakingHomeModeSprintDescription =>
      'Откуцај што више речи за време.';

  @override
  String get matchmakingHomeModeDuelDescription =>
      'Преводилачки дуел. Види реч и откуцај је на другом језику.';

  @override
  String get roomEntryModeSprintTitle => 'Спринт на време';

  @override
  String get roomEntryModeDuelTitle => 'Дуел';

  @override
  String get roomEntryModeSprintDescription => 'Заврши што више речи за време.';

  @override
  String get roomEntryModeDuelDescription =>
      'Преводилачки дуел: види реч и откуцај је на другом језику.';

  @override
  String get roomEntryCreateRoom => 'НАПРАВИ СОБУ';

  @override
  String get roomEntryJoinRoom => 'Придружи се соби';

  @override
  String get roomEntryPracticeSinglePlayer => 'Вежба (један играч)';

  @override
  String get lobbyRoomNotSpecified => 'Соба није наведена';

  @override
  String get lobbyOpenFromValidRoom => 'Отвори овај екран из важеће собе.';

  @override
  String get lobbyRoomLoadError => 'Соба није могла да се учита';

  @override
  String get lobbyCheckConnectionRetry => 'Провери везу и покушај поново.';

  @override
  String get lobbyLoadingRoom => 'УЧИТАВАЊЕ СОБЕ…';

  @override
  String get lobbyRoomClosed => 'Соба је затворена';

  @override
  String get lobbyRoomClosedMessage =>
      'Домаћин ју је затворио или више не постоји.';

  @override
  String get lobbyStartingMatch => 'ПРИПРЕМА МЕЧА…';

  @override
  String get lobbyBackToHome => 'Назад на почетну';

  @override
  String get lobbyHostReconnecting => 'ДОМАЋИН СЕ ИСКЉУЧИО';

  @override
  String lobbyHostReconnectingMessage(int seconds) {
    return 'Домаћин је изгубио везу. Поновно повезивање… (${seconds}s)';
  }

  @override
  String get homeRecoverRoomTitle => 'Пронађена отворена соба';

  @override
  String homeRecoverRoomMessage(int seconds) {
    return 'Желиш ли да је вратиш? (${seconds}s)';
  }

  @override
  String get homeRecoverRoomYes => 'Врати';

  @override
  String get homeRecoverRoomNo => 'Затвори';

  @override
  String get homeRecoverRoomGone => 'Соба више није доступна';

  @override
  String get lobbyWaitingRivals => 'ЧЕКАЊЕ ПРОТИВНИКА…';

  @override
  String lobbyPlayersCount(Object maxPlayers, Object players) {
    return 'ИГРАЧИ  $players/$maxPlayers';
  }

  @override
  String get lobbyLeaveRoom => 'Напусти собу';

  @override
  String get lobbyHostWaitingPlayers => 'ЧЕКАЊЕ ИГРАЧА… (МИНИМУМ 2)';

  @override
  String get lobbyAllMustBeReady => 'СВИ МОРАЈУ ДА ОЗНАЧЕ СПРЕМНО ЗА ПОЧЕТАК';

  @override
  String get lobbyRoomSettingsTitle => 'ПОДЕШАВАЊА СОБЕ';

  @override
  String get lobbySettingTimer => 'Тајмер';

  @override
  String get lobbySettingVisibility => 'Видљивост';

  @override
  String get lobbyVisibilityPublic => 'Јавна';

  @override
  String get lobbyVisibilityPrivate => 'Приватна';

  @override
  String get lobbySettingTranslation => 'Превод';

  @override
  String get lobbySettingCategory => 'Категорија';

  @override
  String get lobbyCategoryAll => 'Све';

  @override
  String get lobbySettingPlayers => 'Играчи';

  @override
  String get lobbyEditSettings => 'Измени подешавања';

  @override
  String get lobbyStartMatch => 'Започни меч';

  @override
  String get lobbyReadyLabel => 'Спреман!';

  @override
  String get lobbyNotReadyLabel => 'Спреман сам';

  @override
  String get lobbyWaitingForHost => 'ЧЕКАЊЕ ДОМАЋИНА ДА ЗАПОЧНЕ МЕЧ';

  @override
  String get lobbyMarkReadyPrompt => 'ОЗНАЧИ СПРЕМНО КАД СИ СПРЕМАН';

  @override
  String get hostDisconnected => 'ДОМАЋИН СЕ ИСКЉУЧИО';

  @override
  String hostDisconnectedMessage(int seconds) {
    return 'Домаћин је изгубио везу током меча. Излазак… (${seconds}s)';
  }

  @override
  String get lobbyHostBadge => 'ДОМАЋИН';

  @override
  String get lobbyYouBadge => 'ТИ';

  @override
  String get lobbyReadyStatus => 'СПРЕМАН';

  @override
  String get lobbyWaitingStatus => 'ЧЕКАЊЕ…';

  @override
  String lobbyRoomCode(Object code) {
    return 'СОБА: $code';
  }

  @override
  String get createRoomEditTitle => 'ИЗМЕНИ СОБУ';

  @override
  String get createRoomCreateTitle => 'Направи собу';

  @override
  String get createRoomPlayersTitle => 'Играчи';

  @override
  String get createRoomPlayersRangeHint => 'СОБЕ ОД 2 ДО 8 ИГРАЧА У ИСТОМ МЕЧУ';

  @override
  String get createRoomTimerTitle => 'Време меча';

  @override
  String get createRoomDirectionTitle => 'Смер превођења';

  @override
  String get createRoomDirectionEsToEn => 'ES → EN';

  @override
  String get createRoomDirectionEnToEs => 'EN → ES';

  @override
  String get createRoomCategoryTitle => 'Категорија';

  @override
  String get createRoomLoadingCategories => 'УЧИТАВАЊЕ КАТЕГОРИЈА…';

  @override
  String get createRoomCategoryAll => 'Све';

  @override
  String get createRoomVisibilityTitle => 'Видљивост';

  @override
  String get createRoomVisibilityPrivate => 'Приватна';

  @override
  String get createRoomVisibilityPublic => 'Јавна';

  @override
  String get createRoomVisibilityPrivateHint =>
      'ПРИВАТНЕ СОБЕ СЕ МОГУ ОТВОРИТИ САМО КОДОМ ОД 4 ЗНАКА';

  @override
  String get createRoomSaving => 'Чување…';

  @override
  String get createRoomCreating => 'Прављење собе…';

  @override
  String get createRoomSaveChanges => 'Сачувај измене';

  @override
  String get joinRoomTitle => 'Придружи се соби';

  @override
  String get joinRoomModeSprintTitle => 'Спринт';

  @override
  String get joinRoomModeDuelTitle => 'Преводилачки дуел';

  @override
  String get joinRoomModeSprintDescription => 'Заврши што више речи за минут.';

  @override
  String get joinRoomModeDuelDescription =>
      'Погледај реч и откуцај њен превод на супротни језик.';

  @override
  String get joinRoomCodeInputHint => 'XXXX';

  @override
  String get joinRoomJoining => 'Придруживање…';

  @override
  String get joinRoomJoin => 'Придружи се';

  @override
  String get joinRoomCodeHint =>
      'ТРАЖИ ОД ПРОТИВНИКА КОД ОД 4 ЗНАКА ИЛИ СЕ ПРИДРУЖИ ЈАВНОЈ СОБИ.';

  @override
  String get joinRoomNeedCode => 'Унеси код од 4 знака';

  @override
  String get joinRoomPublicRoomsTitle => 'ЈАВНЕ СОБЕ';

  @override
  String get joinRoomModeDuelTag => 'ДУЕЛ';

  @override
  String get joinRoomModeSprintTag => 'СПРИНТ';

  @override
  String get joinRoomPublicRoomsError => 'ЈАВНЕ СОБЕ НИСУ МОГЛЕ ДА СЕ УЧИТАЈУ';

  @override
  String joinRoomRoomMetaLine(Object mode, Object seconds) {
    return '${seconds}S · $mode';
  }

  @override
  String get joinRoomEmptyPublicRooms => 'ТРЕНУТНО НЕМА ЈАВНИХ СОБА';

  @override
  String get joinRoomEmptyPublicRoomsHint =>
      'НАПРАВИ СОБУ ИЛИ ПОДЕЛИ СВОЈ КОД СА ПРОТИВНИКОМ.';

  @override
  String get practiceConfigTitle => 'Подешавање вежбе';

  @override
  String get practiceConfigModeSprintTitle => 'Спринт';

  @override
  String get practiceConfigModeDuelTitle => 'Преводилачки дуел';

  @override
  String get practiceConfigModeSprintDescription =>
      'Вежбај само речи, без противника.';

  @override
  String get practiceConfigModeDuelDescription =>
      'Вежбај само преводе, без противника.';

  @override
  String get practiceConfigTimerTitle => 'Време меча';

  @override
  String get practiceConfigDirectionTitle => 'Смер превођења';

  @override
  String get practiceConfigDirectionEsToEn => 'ES → EN';

  @override
  String get practiceConfigDirectionEnToEs => 'EN → ES';

  @override
  String get practiceConfigCategoryTitle => 'Категорија';

  @override
  String get practiceConfigLoadingCategories => 'УЧИТАВАЊЕ КАТЕГОРИЈА…';

  @override
  String get practiceConfigCategoryAll => 'Све';

  @override
  String get practiceConfigStart => 'Започни вежбу';

  @override
  String get practiceResultScoreHitsLabel => 'ПОГОЦИ';

  @override
  String get practiceResultScoreWordsLabel => 'РЕЧИ';

  @override
  String get practiceResultGoodPractice => 'ОДЛИЧНА ВЕЖБА!';

  @override
  String get practiceResultWpmLabel => 'WPM';

  @override
  String get practiceResultAccuracyLabel => 'ТАЧНОСТ';

  @override
  String get practiceResultPlayAgain => 'Играј поново';

  @override
  String get practiceResultBackToMenu => 'Назад у мени';

  @override
  String get sprintScreenClassification => 'Ранг листа';

  @override
  String sprintScreenTimeLeft(Object seconds) {
    return '${seconds}s преостало';
  }

  @override
  String sprintScreenRivalProgress(Object percent) {
    return '$percent%';
  }

  @override
  String get sprintScreenReopenKeyboard => 'Куцај';

  @override
  String liveOpponentRowPercent(Object percent) {
    return '$percent%';
  }

  @override
  String get dangerZoneLabel => 'ОПАСНА ЗОНА';

  @override
  String get sprintResultWordsLabel => 'Речи';

  @override
  String get sprintResultHitsLabel => 'Погоци';

  @override
  String get sprintResultWpmLabel => 'WPM';

  @override
  String get sprintResultPrecisionLabel => 'Тачност';

  @override
  String get sprintResultVictoryTitle => 'ПОБЕДА!';

  @override
  String get sprintResultDefeatTitle => 'ПОРАЗ';

  @override
  String get sprintResultDrawTitle => 'НЕРЕШЕНО!';

  @override
  String get sprintResultWonSummary => 'Развалио си тастатуру';

  @override
  String get sprintResultLostSummary => 'Није твој дан, овај пут је за';

  @override
  String get sprintResultDrawSummary => 'Потпуно изједначено са';

  @override
  String get sprintResultBackToMenu => 'Назад у мени';

  @override
  String get resultPodiumRowPoints => 'ПОЕНА';

  @override
  String get duelWaitingPlayers => 'ЧЕКАЊЕ ИГРАЧА ДА ЗАВРШЕ';

  @override
  String get duelTitle => 'ДУЕЛ';

  @override
  String duelTimer(Object timeLeft) {
    return '00:$timeLeft';
  }

  @override
  String duelRound(Object current, Object total) {
    return 'РУНДА $current/$total';
  }

  @override
  String get duelNoWords => 'НЕМА РЕЧИ';

  @override
  String get duelInputHint => 'Откуцај превод…';

  @override
  String duelSkipCount(Object skips) {
    return 'Промени реч ($skips)';
  }

  @override
  String get duelDontKnow => 'Не знам · промени';

  @override
  String duelOppRowPoints(Object score) {
    return '$score поена';
  }

  @override
  String get profileTitle => 'УПРАВЉАЊЕ ПРОФИЛОМ';

  @override
  String get settingsTitle => 'Општа подешавања';

  @override
  String get settingsNameUpdated => 'Име ажурирано';

  @override
  String settingsError(Object error) {
    return 'Грешка: $error';
  }

  @override
  String get settingsDisplayName => 'Приказано име';

  @override
  String get settingsSaveName => 'Сачувај име';

  @override
  String get settingsSound => 'Звук';

  @override
  String get settingsSoundEffects => 'Звучни ефекти';

  @override
  String get settingsSoundEffectsSubtitle =>
      'Укључи или искључи звуке апликације.';

  @override
  String get settingsSession => 'Сесија';

  @override
  String get settingsSignOut => 'Одјави се';

  @override
  String get settingsDeleteAccount => 'Обриши налог';

  @override
  String get settingsDeleteConfirm =>
      'Твој cloud профил и локални подаци биће обрисани. Ово се не може опозвати. Настави?';

  @override
  String get settingsDeleteNeedsLogin =>
      'Из безбедносних разлога, пријави се поново и покушај још једном.';

  @override
  String get settingsHelp => 'Помоћ';

  @override
  String get settingsLanguage => 'Језик';

  @override
  String get settingsLanguageEnglish => 'Енглески';

  @override
  String get settingsLanguageSpanish => 'Шпански';

  @override
  String get settingsLanguageSerbian => 'Српски';

  @override
  String get settingsLocalDataNotice =>
      'Подешавања профила попут језика или звукова чувају се локално на овом уређају.';

  @override
  String profileError(Object error) {
    return 'Грешка: $error';
  }

  @override
  String get profileGuestAccount => 'ГОСТ НАЛОГ';

  @override
  String get profileConnectedAccount => 'ПОВЕЗАНИ НАЛОГ';

  @override
  String get profileSettingsSubtitle => 'Име, звук и сесија';

  @override
  String get profileChangeIcon => 'Промени иконицу';

  @override
  String get profileChooseAvatar => 'Изабери свој аватар';

  @override
  String get profileGlobalStatsSubtitle => 'WPM, тачност и победе';

  @override
  String get profileFeedback => 'Повратне информације';

  @override
  String get profileFeedbackSubtitle => 'Пошаљи нам своје мишљење';

  @override
  String get profileDefaultName => 'Играч';

  @override
  String avatarPickerError(Object error) {
    return 'Грешка: $error';
  }

  @override
  String get avatarPickerUpdated => 'Иконица ажурирана';

  @override
  String avatarLocked(Object price) {
    return '🔒 $price';
  }

  @override
  String get avatarBuyConfirmTitle => 'Купи аватар';

  @override
  String avatarBuyConfirmBody(Object coins, Object price) {
    return 'Овај аватар кошта $price новчића. Имаш $coins. Желиш ли да га купиш?';
  }

  @override
  String get avatarPurchaseInsufficientCoins =>
      'Немаш довољно новчића. Погледај рекламу да зарадиш више.';

  @override
  String get avatarPurchaseSuccess => 'Аватар откључан!';

  @override
  String get avatarPurchaseError =>
      'Аватар није могао да се купи. Покушај поново.';

  @override
  String get lanConnectionLost => 'Веза изгубљена';

  @override
  String watchAdForCoins(Object coins) {
    return 'Погледај рекламу: +$coins новчића';
  }

  @override
  String watchAdRewardEarned(Object coins) {
    return 'Зарадио си $coins новчића!';
  }

  @override
  String get watchAdNotReady =>
      'Тренутно нема доступне рекламе. Покушај поново за неколико секунди.';

  @override
  String get avatarCategoryRobots => 'Роботи';

  @override
  String get avatarCategoryCriaturas => 'Створења';

  @override
  String get avatarCategoryPixel => 'Пиксел';

  @override
  String get avatarCategoryEmojis => 'Емоџији';

  @override
  String get globalStatsTitle => 'Глобална статистика';

  @override
  String globalStatsError(Object error) {
    return 'Грешка: $error';
  }

  @override
  String get globalStatsTotalGames => 'Укупно игара';

  @override
  String get globalStatsWins => 'Победе';

  @override
  String get globalStatsAverageWpm => 'Просечан WPM';

  @override
  String get globalStatsBestWpm => 'Најбољи WPM';

  @override
  String get globalStatsAverageAccuracy => 'Просечна тачност';

  @override
  String get historyTitle => 'ИСТОРИЈА';

  @override
  String historyError(Object error) {
    return 'Грешка: $error';
  }

  @override
  String get historyInfoHelper =>
      'Подаци о историји игара чувају се локално на овом уређају.';

  @override
  String get matchCardSprintMode => 'Спринт 60s';

  @override
  String get matchCardDuelMode => 'Дуел';

  @override
  String matchCardDate(
    Object day,
    Object hour,
    Object minute,
    Object month,
    Object year,
  ) {
    return '$day/$month/$year · $hour:$minute';
  }

  @override
  String get matchCardStatWords => 'РЕЧИ';

  @override
  String get matchCardStatWpm => 'WPM';

  @override
  String get matchCardStatAcc => 'ТАЧ';

  @override
  String get emptyHistoryTitle => 'ЈОШ НЕМА МЕЧЕВА';

  @override
  String get emptyHistorySubtitle =>
      'ТВОЈИ МЕЧЕВИ ЋЕ СЕ ПОЈАВИТИ ОВДЕ КАД ЗАВРШИШ ЈЕДАН.';

  @override
  String get feedbackTitle => 'Пошаљи повратне информације';

  @override
  String get feedbackTitleSending => 'Слање…';

  @override
  String get feedbackHeaderTitle => 'ПРИЈАВИ ПРОБЛЕМ';

  @override
  String get feedbackHeaderSubtitle => 'РЕЦИ НАМ ШТА СЕ ДЕСИЛО И ПРЕГЛЕДАЋЕМО';

  @override
  String get feedbackTypeLabel => 'ТИП';

  @override
  String get feedbackProblemLabel => 'ПРОБЛЕМ';

  @override
  String get feedbackMessageHint => 'Опиши проблем…';

  @override
  String feedbackReportedBy(Object userName) {
    return 'Пријавио: $userName';
  }

  @override
  String get feedbackFallbackName => 'Играч';

  @override
  String get feedbackSent => 'Повратне информације послате. Хвала!';

  @override
  String get feedbackErrorSubmit =>
      'Повратне информације нису могле да се пошаљу. Покушај поново.';

  @override
  String get feedbackCategoryBug => 'Грешка';

  @override
  String get feedbackCategoryIdea => 'Идеја';

  @override
  String get feedbackCategoryOther => 'Остало';

  @override
  String get splashTitle => 'TYPE FAST';

  @override
  String get splashTagline => 'КУЦАЈ. ТАКМИЧИ СЕ. ПОБЕДИ.';

  @override
  String get splashStepFirebase => 'Firebase';

  @override
  String get splashStepHive => 'Lokalno skladište';

  @override
  String get splashStepAds => 'Oglasi';

  @override
  String get splashStepAudio => 'Zvuk';

  @override
  String get splashStepSession => 'Sesija';

  @override
  String get shellTabHome => 'Борба';

  @override
  String get shellTabHistory => 'Историја';

  @override
  String get shellTabProfile => 'Профил';

  @override
  String get matchmakingHomeModeBastaTitle => 'Баста';

  @override
  String get matchmakingHomeModeBastaDescription =>
      'Попуни сваку категорију пре него што време истекне.';

  @override
  String get roomEntryModeBastaTitle => 'Баста';

  @override
  String get roomEntryModeBastaDescription =>
      'Попуни сваку категорију пре него што време истекне.';

  @override
  String get practiceConfigModeBastaTitle => 'Баста';

  @override
  String get practiceConfigModeBastaDescription =>
      'Вежбај писање речи за сваку категорију, без противника.';

  @override
  String get practiceConfigCategoriesTitle => 'Категорије';

  @override
  String get practiceConfigCategoryHint => 'Нова категорија';

  @override
  String get practiceConfigEmptyCategoriesHint =>
      'Додај најмање једну категорију';

  @override
  String get bastaDefaultCategoryAnimal => 'Животиња';

  @override
  String get bastaDefaultCategoryCityOrCountry => 'Град или држава';

  @override
  String get bastaDefaultCategoryFood => 'Храна';

  @override
  String get bastaDefaultCategoryName => 'Име';

  @override
  String get createRoomRoundsTitle => 'Рунде';

  @override
  String get createRoomCategoriesTitle => 'Категорије';

  @override
  String get createRoomCategoryHint => 'Нова категорија';

  @override
  String get createRoomEmptyCategoriesHint => 'Додај најмање једну категорију';

  @override
  String get lobbySettingRounds => 'Рунде';

  @override
  String get lobbySettingCategories => 'Категорије';

  @override
  String get bastaLetterTitle => 'Слово рунде';

  @override
  String get bastaLetterLabel => 'Слово';

  @override
  String get bastaLetterSpinPrompt => 'Заврти точак да изабереш слово за све';

  @override
  String get bastaLetterSpin => 'Заврти';

  @override
  String get bastaLetterWaiting => 'Чекање вртења…';

  @override
  String bastaRoundLabel(int current, int total) {
    return 'Рунда $current/$total';
  }

  @override
  String get bastaGameStop => 'Стоп';

  @override
  String get bastaGameStopHint => 'Завршава рунду за све';

  @override
  String get bastaGameStopIncompleteHint => 'Попуни сваку категорију за стоп';

  @override
  String get bastaGameTimer => 'Време';

  @override
  String bastaGameFilledCount(Object filled, Object total) {
    return '$filled/$total одговорено';
  }

  @override
  String get bastaGameNoCategories => 'Нема категорија у овој рунди';

  @override
  String get bastaGameInputHint => 'Куцај…';

  @override
  String get bastaCorrectionTitle => 'Исправка';

  @override
  String get bastaCorrectionSubtitle => 'Одбаци неисправне речи';

  @override
  String get bastaCorrectionRejected => 'Одбијено';

  @override
  String get bastaCorrectionFinish => 'Заврши исправку';

  @override
  String get bastaYouLabel => 'Ти';

  @override
  String get bastaResultTitle => 'Резултати';

  @override
  String get bastaResultDrawLabel => 'Нерешено је!';

  @override
  String get bastaResultNextRound => 'Следећа рунда';

  @override
  String get bastaResultMarkReady => 'Означи спремно';

  @override
  String get bastaResultReadyDone => 'Спремно!';

  @override
  String bastaResultWaitingOthers(int done, int total) {
    return 'Чекање осталих играча ($done/$total)';
  }

  @override
  String get bastaResultWaitingHost => 'Чекање домаћина…';

  @override
  String get bastaResultBackHome => 'Назад у мени';

  @override
  String bastaScorePoints(Object points) {
    return '$points поена';
  }

  @override
  String get bastaScoreTotal => 'Укупно';

  @override
  String get bastaScoreRound => 'Рунда';

  @override
  String get roomEntryHelpTooltip => 'Како се игра';

  @override
  String get gameRulesTitle => 'Како се игра';

  @override
  String get gameRulesObjectiveTitle => 'Циљ';

  @override
  String get gameRulesHowToTitle => 'Како се игра';

  @override
  String get gameRulesRulesTitle => 'Правила';

  @override
  String get gameRulesScoringTitle => 'Бодовање';

  @override
  String get gameRulesObjectiveSprint =>
      'Откуцај што више речи пре него што време истекне.';

  @override
  String get gameRulesHowToSprint =>
      '• Речи падају одозго.\n• Куцај да закључаш активну реч.\n• Заврши тачну реч за 1 поен.\n• Грешка враћа на исправан префикс.';

  @override
  String get gameRulesRulesSprint =>
      '• Подесиво време: 30, 60, 90, 120 s (180 s на LAN-у).\n• Сви играју исту листу речи.\n• Највећи скор кад време истекне побеђује.';

  @override
  String get gameRulesScoringSprint =>
      '• 1 поен по завршеној речи.\n• WPM = (знакови / 5) / минути.\n• Тачност = (знакови - грешке) / знакови.';

  @override
  String get gameRulesObjectiveDuel =>
      'Преведи више речи од противника пре него што време истекне.';

  @override
  String get gameRulesHowToDuel =>
      '• Погледај реч и откуцај њен превод.\n• Притисни Enter за потврду и настави.\n• Користи промену да прескочиш ону коју не знаш.\n• Подесив смер: ES → EN или EN → ES.';

  @override
  String get gameRulesRulesDuel =>
      '• Исти сет речи за све (24 онлајн, 20 на LAN-у).\n• Подесиво трајање: 30, 60, 90, 120 s.\n• Провере занемарују велика слова, размаке и интерпункцију.';

  @override
  String get gameRulesScoringDuel =>
      '• 1 поен по поготку.\n• Нерешено: побеђује ко има најмање прескока.\n• Затим: побеђује највећи WPM.';

  @override
  String get gameRulesObjectiveBasta =>
      'Освој највише поена после Н рунди писањем једне речи по категорији на извучено слово.';

  @override
  String get gameRulesHowToBasta =>
      '• Точак бира једно слово за све.\n• Напиши једну реч по категорији на то слово.\n• Попуни све и притисни СТОП да затвориш рунду.\n• Одбаци неисправне речи у исправци.';

  @override
  String get gameRulesRulesBasta =>
      '• СТОП ради само кад је све попуњено.\n• 60 s по рунди, 5 рунди подразумевано (1 у вежби).\n• Празно је 0 и већински вето поништава реч.';

  @override
  String get gameRulesScoringBasta =>
      '• Јединствена исправна реч: 10 поена.\n• Поновљена реч: по 5 поена.\n• Неисправна, одбачена или празна: 0 поена.';
}
