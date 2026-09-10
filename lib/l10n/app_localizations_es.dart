// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Type Fast';

  @override
  String get dialogOk => 'Aceptar';

  @override
  String get dialogCancel => 'Cancelar';

  @override
  String get dialogRetry => 'Reintentar';

  @override
  String get dialogClose => 'Cerrar';

  @override
  String get dialogConfirm => 'Confirmar';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get errorNoConnection => 'Sin conexión. Revisa tu internet.';

  @override
  String get authLoginErrorTitle => 'No se pudo entrar';

  @override
  String get authLoginMissingDataTitle => 'Faltan datos';

  @override
  String get authLoginEmptyEmailMessage =>
      'Escribe tu correo para poder entrar.';

  @override
  String get authLoginInvalidEmailTitle => 'Correo inválido';

  @override
  String get authLoginInvalidEmailMessage =>
      'Ese correo no tiene un formato válido. Revísalo.';

  @override
  String get authLoginEmptyPasswordMessage => 'Escribe tu contraseña.';

  @override
  String get authLoginAuthenticating => 'Autenticando...';

  @override
  String get authLoginEmailLabel => 'Email';

  @override
  String get authLoginEmailHint => 'player@domain.com';

  @override
  String get authLoginPasswordLabel => 'Password';

  @override
  String get authLoginPasswordHint => '••••••••';

  @override
  String get authLoginButton => 'Entrar';

  @override
  String get authLoginGoogleButton => 'Continuar con Google';

  @override
  String get authLoginGuestLink => 'Jugar como invitado';

  @override
  String get authLoginCreateAccountLink => 'No tienes cuenta? Crea una';

  @override
  String get authLoginTitle => 'Inicia Sesión';

  @override
  String get authSignUpTitle => 'Crear Cuenta';

  @override
  String get authLoginForgotPasswordLink => '¿Olvidaste tu contraseña?';

  @override
  String get authLoginTermsPrefix => 'Al continuar aceptas los';

  @override
  String get authLoginTermsLinkLabel => 'Términos y Condiciones';

  @override
  String get authLoginTermsAndLabel => 'y';

  @override
  String get authLoginPrivacyLinkLabel => 'Política de Privacidad';

  @override
  String get authForgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get authForgotPasswordSubtitle =>
      'Escribe tu correo y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get authForgotPasswordEmailHint => 'player@domain.com';

  @override
  String get authForgotPasswordEmptyEmailMessage => 'Escribe tu correo.';

  @override
  String get authForgotPasswordInvalidEmailMessage =>
      'Ese correo no tiene un formato válido.';

  @override
  String get authForgotPasswordSubmitButton => 'Enviar';

  @override
  String get authForgotPasswordSuccessTitle => 'Correo enviado';

  @override
  String get authForgotPasswordSuccessMessage =>
      'Revisa tu bandeja de entrada para restablecer tu contraseña.';

  @override
  String get authSignUpMissingNameMessage => 'Escribe un nombre de usuario.';

  @override
  String get authSignUpMissingDataTitle => 'Faltan datos';

  @override
  String get authSignUpMissingEmailMessage => 'Escribe tu correo.';

  @override
  String get authSignUpWeakPasswordTitle => 'Contraseña débil';

  @override
  String get authSignUpWeakPasswordMessage =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get authSignUpEmptyConfirmMessage =>
      'Repite la contraseña para confirmarla.';

  @override
  String get authSignUpMismatchTitle => 'Contraseñas distintas';

  @override
  String get authSignUpMismatchMessage =>
      'Las contraseñas no coinciden. Revísalas e inténtalo de nuevo.';

  @override
  String get authSignUpErrorTitle => 'Error';

  @override
  String get authSignUpSubtitle =>
      'Elige un nombre de usuario y empieza a competir.';

  @override
  String get authSignUpNameLabel => 'Nombre de usuario';

  @override
  String get authSignUpNameHint => 'Nombre o apodo favorito';

  @override
  String get authSignUpEmailLabel => 'Correo';

  @override
  String get authSignUpEmailHint => 'usuario@correo.com';

  @override
  String get authSignUpPasswordLabel => 'Contraseña';

  @override
  String get authSignUpPasswordHint => 'mínimo 6 caracteres';

  @override
  String get authSignUpConfirmLabel => 'Repetir contraseña';

  @override
  String get authSignUpConfirmHint => 'repite tu contraseña';

  @override
  String get authSignUpMismatchInlineError => 'Las contraseñas no coinciden';

  @override
  String get authSignUpSubmitButton => 'Crear cuenta';

  @override
  String get authSignUpLoginLink => '¿Ya tienes cuenta? Entra';

  @override
  String get authErrorInvalidEmail => 'El email no es válido.';

  @override
  String get authErrorUserDisabled => 'La cuenta fue deshabilitada.';

  @override
  String get authErrorInvalidCredentials => 'Credenciales incorrectas.';

  @override
  String get authErrorWrongPassword => 'Contraseña incorrecta.';

  @override
  String get authErrorEmailInUse => 'Ya existe una cuenta con ese email.';

  @override
  String get authErrorWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get authErrorTooManyRequests =>
      'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get authErrorNoConnection => 'Sin conexión a internet.';

  @override
  String get authErrorOperationNotAllowed =>
      'Esta operación no está permitida.';

  @override
  String get authErrorSignInFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get authErrorGoogleNotConfigured =>
      'No se pudo iniciar sesión con Google: falta configurar el login de Google en la consola de Firebase.';

  @override
  String get authErrorSignInFailedGoogle =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get authErrorGoogleBlocked =>
      'No pudimos conectar con los servidores de Google. Si tu red bloquea estos servicios, probá activando una VPN e intentá de nuevo.';

  @override
  String get matchmakingHomeGreeting => 'FAST TYPER';

  @override
  String matchmakingHomeGreetingHello(Object name) {
    return '¡HOLA, $name!';
  }

  @override
  String get matchmakingHomeSelectMode => 'SELECCIONA UN MODO';

  @override
  String get matchmakingHomeModeSprintTitle => 'Contrarreloj';

  @override
  String get matchmakingHomeModeDuelTitle => 'DUELO';

  @override
  String get matchmakingHomeModeDuelTag => 'Traducción';

  @override
  String get matchmakingHomeModeSprintDescription =>
      'Escribe tantas palabras como puedas en 60 segundos.';

  @override
  String get matchmakingHomeModeDuelDescription =>
      'Duelo de traducción. Ve la palabra y escríbela en el otro idioma.';

  @override
  String get roomEntryModeSprintTitle => 'Sprint';

  @override
  String get roomEntryModeDuelTitle => 'Duelo';

  @override
  String get roomEntryModeSprintDescription =>
      'Completa el máximo de palabras en 1 minuto.';

  @override
  String get roomEntryModeDuelDescription =>
      'Duelo de traducción: ve la palabra y escríbela en el otro idioma.';

  @override
  String get roomEntryCreateRoom => 'Crear Sala';

  @override
  String get roomEntryJoinRoom => 'Unirme a sala';

  @override
  String get roomEntryPracticeSinglePlayer => 'Practicar (un jugador)';

  @override
  String get lobbyRoomNotSpecified => 'Sala no especificada';

  @override
  String get lobbyOpenFromValidRoom =>
      'Abre esta pantalla desde una sala válida.';

  @override
  String get lobbyRoomLoadError => 'No se pudo cargar la sala';

  @override
  String get lobbyCheckConnectionRetry =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get lobbyLoadingRoom => 'CARGANDO SALA…';

  @override
  String get lobbyRoomClosed => 'La sala se cerró';

  @override
  String get lobbyRoomClosedMessage => 'El anfitrión la cerró o ya no existe.';

  @override
  String get lobbyStartingMatch => 'PREPARANDO PARTIDA…';

  @override
  String get lobbyBackToHome => 'Volver al inicio';

  @override
  String get lobbyHostReconnecting => 'HOST DESCONECTADO';

  @override
  String lobbyHostReconnectingMessage(int seconds) {
    return 'El host perdió la conexión. Reconectando… ($seconds s)';
  }

  @override
  String get homeRecoverRoomTitle => 'Sala abierta encontrada';

  @override
  String homeRecoverRoomMessage(int seconds) {
    return '¿Deseas recuperarla? ($seconds s)';
  }

  @override
  String get homeRecoverRoomYes => 'Recuperar';

  @override
  String get homeRecoverRoomNo => 'Cerrar';

  @override
  String get homeRecoverRoomGone => 'La sala ya no está disponible';

  @override
  String get lobbyWaitingRivals => 'ESPERANDO RIVALES…';

  @override
  String lobbyPlayersCount(Object maxPlayers, Object players) {
    return 'JUGADORES  $players/$maxPlayers';
  }

  @override
  String get lobbyLeaveRoom => 'Salir de la sala';

  @override
  String get lobbyHostWaitingPlayers => 'ESPERANDO JUGADORES… (MÍNIMO 2)';

  @override
  String get lobbyAllMustBeReady =>
      'TODOS DEBEN MARCARSE COMO LISTOS PARA EMPEZAR';

  @override
  String get lobbyRoomSettingsTitle => 'Ajustes de sala';

  @override
  String get lobbySettingTimer => 'Temporizador';

  @override
  String get lobbySettingVisibility => 'Visibilidad';

  @override
  String get lobbyVisibilityPublic => 'Pública';

  @override
  String get lobbyVisibilityPrivate => 'Privada';

  @override
  String get lobbySettingTranslation => 'Traducción';

  @override
  String get lobbySettingCategory => 'Categoría';

  @override
  String get lobbyCategoryAll => 'Todas';

  @override
  String get lobbySettingPlayers => 'Jugadores';

  @override
  String get lobbyEditSettings => 'Editar ajustes';

  @override
  String get lobbyStartMatch => 'Iniciar partida';

  @override
  String get lobbyReadyLabel => '¡Listo!';

  @override
  String get lobbyNotReadyLabel => 'Estoy listo';

  @override
  String get lobbyWaitingForHost => 'ESPERANDO A QUE EL HOST INICIE LA PARTIDA';

  @override
  String get lobbyMarkReadyPrompt => 'MARCA LISTO CUANDO ESTÉS PREPARADO';

  @override
  String get hostDisconnected => 'HOST DESCONECTADO';

  @override
  String hostDisconnectedMessage(int seconds) {
    return 'El host perdió la conexión a mitad de la partida. Abandonando… ($seconds s)';
  }

  @override
  String get lobbyHostBadge => 'ANFITRIÓN';

  @override
  String get lobbyYouBadge => 'TÚ';

  @override
  String get lobbyReadyStatus => 'LISTO';

  @override
  String get lobbyWaitingStatus => 'ESPERANDO…';

  @override
  String lobbyRoomCode(Object code) {
    return 'SALA: $code';
  }

  @override
  String get createRoomEditTitle => 'Editar sala';

  @override
  String get createRoomCreateTitle => 'Crear Sala';

  @override
  String get createRoomPlayersTitle => 'Jugadores';

  @override
  String get createRoomPlayersRangeHint =>
      'SALAS DE 2 A 8 JUGADORES EN LA MISMA PARTIDA';

  @override
  String get createRoomTimerTitle => 'Tiempo de partida';

  @override
  String get createRoomDirectionTitle => 'Dirección de traducción';

  @override
  String get createRoomDirectionEsToEn => 'ES → EN';

  @override
  String get createRoomDirectionEnToEs => 'EN → ES';

  @override
  String get createRoomCategoryTitle => 'Categoría';

  @override
  String get createRoomLoadingCategories => 'CARGANDO CATEGORÍAS…';

  @override
  String get createRoomCategoryAll => 'Todas';

  @override
  String get createRoomVisibilityTitle => 'Visibilidad';

  @override
  String get createRoomVisibilityPrivate => 'Privada';

  @override
  String get createRoomVisibilityPublic => 'Pública';

  @override
  String get createRoomVisibilityPrivateHint =>
      'LAS SALAS PRIVADAS SOLO SE ABREN CON EL CÓDIGO DE 4 CARACTERES';

  @override
  String get createRoomSaving => 'Guardando…';

  @override
  String get createRoomCreating => 'Creando sala…';

  @override
  String get createRoomSaveChanges => 'Guardar cambios';

  @override
  String get joinRoomTitle => 'Unirme a Sala';

  @override
  String get joinRoomModeSprintTitle => 'Sprint';

  @override
  String get joinRoomModeDuelTitle => 'Duelo traducción';

  @override
  String get joinRoomModeSprintDescription =>
      'Completa el máximo de palabras en un minuto.';

  @override
  String get joinRoomModeDuelDescription =>
      'Mira la palabra y escribe su traducción al idioma contrario.';

  @override
  String get joinRoomCodeInputHint => 'XXXX';

  @override
  String get joinRoomJoining => 'Uniendo…';

  @override
  String get joinRoomJoin => 'Unirme';

  @override
  String get joinRoomCodeHint =>
      'PIDE EL CÓDIGO DE 4 CARACTERES A TU RIVAL O ÚNETE A UNA SALA PÚBLICA.';

  @override
  String get joinRoomNeedCode => 'Introduce el código de 4 caracteres';

  @override
  String get joinRoomPublicRoomsTitle => 'SALAS PÚBLICAS';

  @override
  String get joinRoomModeDuelTag => 'DUELO';

  @override
  String get joinRoomModeSprintTag => 'SPRINT';

  @override
  String get joinRoomPublicRoomsError =>
      'NO SE PUDIERON CARGAR LAS SALAS PÚBLICAS';

  @override
  String joinRoomRoomMetaLine(Object mode, Object seconds) {
    return '${seconds}S · $mode';
  }

  @override
  String get joinRoomEmptyPublicRooms => 'NO HAY SALAS PÚBLICAS AHORA';

  @override
  String get joinRoomEmptyPublicRoomsHint =>
      'CREA UNA SALA O COMPARTE TU CÓDIGO CON UN RIVAL.';

  @override
  String get practiceConfigTitle => 'Configurar práctica';

  @override
  String get practiceConfigModeSprintTitle => 'Sprint';

  @override
  String get practiceConfigModeDuelTitle => 'Duelo traducción';

  @override
  String get practiceConfigModeSprintDescription =>
      'Practica solo palabras sin rival.';

  @override
  String get practiceConfigModeDuelDescription =>
      'Practica solo traducciones sin rival.';

  @override
  String get practiceConfigTimerTitle => 'Tiempo de partida';

  @override
  String get practiceConfigDirectionTitle => 'Dirección de traducción';

  @override
  String get practiceConfigDirectionEsToEn => 'ES → EN';

  @override
  String get practiceConfigDirectionEnToEs => 'EN → ES';

  @override
  String get practiceConfigCategoryTitle => 'Categoría';

  @override
  String get practiceConfigLoadingCategories => 'CARGANDO CATEGORÍAS…';

  @override
  String get practiceConfigCategoryAll => 'Todas';

  @override
  String get practiceConfigStart => 'Comenzar práctica';

  @override
  String get practiceResultScoreHitsLabel => 'ACIERTOS';

  @override
  String get practiceResultScoreWordsLabel => 'PALABRAS';

  @override
  String get practiceResultGoodPractice => '¡BUENA PRÁCTICA!';

  @override
  String get practiceResultWpmLabel => 'WPM';

  @override
  String get practiceResultAccuracyLabel => 'PRECISIÓN';

  @override
  String get practiceResultPlayAgain => 'Jugar de nuevo';

  @override
  String get practiceResultBackToMenu => 'Volver al menú';

  @override
  String get sprintScreenClassification => 'CLASIFICACIÓN';

  @override
  String sprintScreenTimeLeft(Object seconds) {
    return '$seconds s Left';
  }

  @override
  String sprintScreenRivalProgress(Object percent) {
    return '$percent%';
  }

  @override
  String get sprintScreenReopenKeyboard => 'Escribir';

  @override
  String liveOpponentRowPercent(Object percent) {
    return '$percent%';
  }

  @override
  String get dangerZoneLabel => 'DANGER ZONE';

  @override
  String get sprintResultWordsLabel => 'PALABRAS';

  @override
  String get sprintResultHitsLabel => 'ACIERTOS';

  @override
  String get sprintResultWpmLabel => 'WPM';

  @override
  String get sprintResultPrecisionLabel => 'PRECISIÓN';

  @override
  String get sprintResultVictoryTitle => '¡VICTORIA!';

  @override
  String get sprintResultDefeatTitle => 'DERROTA';

  @override
  String get sprintResultDrawTitle => '¡EMPATE!';

  @override
  String get sprintResultWonSummary => 'HAS DESTROZADO EL TECLADO';

  @override
  String get sprintResultLostSummary =>
      'HOY NO FUE TU DÍA. ESTA VEZ FUE MEJOR ';

  @override
  String get sprintResultDrawSummary => 'PUNTAJE IDÉNTICO ANTE ';

  @override
  String get sprintResultBackToMenu => 'Volver al menú';

  @override
  String get resultPodiumRowPoints => 'PTS';

  @override
  String get duelWaitingPlayers => 'ESPERANDO QUE TERMINEN JUGADORES';

  @override
  String get duelTitle => 'DUELO';

  @override
  String duelTimer(Object timeLeft) {
    return '00:$timeLeft';
  }

  @override
  String duelRound(Object current, Object total) {
    return 'RONDA $current/$total';
  }

  @override
  String get duelNoWords => 'SIN PALABRAS';

  @override
  String get duelInputHint => 'Escribe la traducción…';

  @override
  String duelSkipCount(Object skips) {
    return 'Cambiar palabra ($skips)';
  }

  @override
  String get duelDontKnow => 'No la sé · cambiar';

  @override
  String duelOppRowPoints(Object score) {
    return '$score PT';
  }

  @override
  String get profileTitle => 'GESTIONA TU PERFIL';

  @override
  String get settingsTitle => 'Ajustes generales';

  @override
  String get settingsNameUpdated => 'Nombre actualizado';

  @override
  String settingsError(Object error) {
    return 'Error: $error';
  }

  @override
  String get settingsDisplayName => 'Nombre visible';

  @override
  String get settingsSaveName => 'Guardar nombre';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsSoundEffects => 'Efectos de sonido';

  @override
  String get settingsSoundEffectsSubtitle =>
      'Activa o desactiva los sonidos de la app.';

  @override
  String get settingsSession => 'Sesión';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteConfirm =>
      'Se borrará tu perfil de la nube y los datos locales. Esta acción no se puede deshacer. ¿Continuar?';

  @override
  String get settingsDeleteNeedsLogin =>
      'Por seguridad vuelve a iniciar sesión e inténtalo de nuevo.';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageEnglish => 'Inglés';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String get settingsLanguageSerbian => 'Serbio';

  @override
  String get settingsLocalDataNotice =>
      'Los datos como preferencias de sonido o idioma se guardan localmente en este dispositivo.';

  @override
  String profileError(Object error) {
    return 'Error: $error';
  }

  @override
  String get profileGuestAccount => 'CUENTA INVITADA';

  @override
  String get profileConnectedAccount => 'CUENTA CONECTADA';

  @override
  String get profileSettingsSubtitle => 'Nombre, sonido y sesión';

  @override
  String get profileChangeIcon => 'Cambiar ícono';

  @override
  String get profileChooseAvatar => 'Elige tu avatar';

  @override
  String get profileGlobalStatsSubtitle => 'WPM, precisión y victorias';

  @override
  String get profileFeedback => 'Feedback';

  @override
  String get profileFeedbackSubtitle => 'Envíanos tu opinión';

  @override
  String get profileDefaultName => 'Jugador';

  @override
  String avatarPickerError(Object error) {
    return 'Error: $error';
  }

  @override
  String get avatarPickerUpdated => 'Ícono actualizado';

  @override
  String avatarLocked(Object price) {
    return '🔒 $price';
  }

  @override
  String get avatarBuyConfirmTitle => 'Comprar avatar';

  @override
  String avatarBuyConfirmBody(Object coins, Object price) {
    return 'Este avatar cuesta $price monedas. Tienes $coins. ¿Quieres comprarlo?';
  }

  @override
  String get avatarPurchaseInsufficientCoins =>
      'No tienes monedas suficientes. Mira un anuncio para ganar más.';

  @override
  String get avatarPurchaseSuccess => '¡Avatar desbloqueado!';

  @override
  String get avatarPurchaseError =>
      'No se pudo comprar el avatar. Intenta de nuevo.';

  @override
  String get lanConnectionLost => 'Conexión perdida';

  @override
  String watchAdForCoins(Object coins) {
    return 'Ver anuncio: +$coins monedas';
  }

  @override
  String watchAdRewardEarned(Object coins) {
    return '¡Ganaste $coins monedas!';
  }

  @override
  String get watchAdNotReady =>
      'No hay anuncio disponible ahora. Intenta de nuevo en unos segundos.';

  @override
  String get avatarCategoryRobots => 'Robots';

  @override
  String get avatarCategoryCriaturas => 'Criaturas';

  @override
  String get avatarCategoryPixel => 'Pixel';

  @override
  String get avatarCategoryEmojis => 'Emojis';

  @override
  String get globalStatsTitle => 'Estadísticas globales';

  @override
  String globalStatsError(Object error) {
    return 'Error: $error';
  }

  @override
  String get globalStatsTotalGames => 'Total de partidas';

  @override
  String get globalStatsWins => 'Victorias';

  @override
  String get globalStatsAverageWpm => 'WPM promedio';

  @override
  String get globalStatsBestWpm => 'Mejor WPM';

  @override
  String get globalStatsAverageAccuracy => 'Precisión promedio';

  @override
  String get historyTitle => 'HISTORIAL';

  @override
  String historyError(Object error) {
    return 'Error: $error';
  }

  @override
  String get historyInfoHelper =>
      'Los datos asociados al historial se guardan localmente en este dispositivo';

  @override
  String get matchCardSprintMode => 'Sprint 60s';

  @override
  String get matchCardDuelMode => 'Duelo';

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
  String get matchCardStatWords => 'WORDS';

  @override
  String get matchCardStatWpm => 'WPM';

  @override
  String get matchCardStatAcc => 'ACC';

  @override
  String get emptyHistoryTitle => 'AÚN NO HAY PARTIDAS';

  @override
  String get emptyHistorySubtitle =>
      'TUS PARTIDAS APARECERÁN AQUÍ CUANDO TERMINES UNA.';

  @override
  String get feedbackTitle => 'Enviar feedback';

  @override
  String get feedbackTitleSending => 'Enviando…';

  @override
  String get feedbackHeaderTitle => 'REPORTA UN PROBLEMA';

  @override
  String get feedbackHeaderSubtitle => 'CUÉNTANOS QUÉ PASÓ Y LO REVISAMOS';

  @override
  String get feedbackTypeLabel => 'TIPO';

  @override
  String get feedbackProblemLabel => 'EL PROBLEMA';

  @override
  String get feedbackMessageHint => 'Describe el problema…';

  @override
  String feedbackReportedBy(Object userName) {
    return 'Reportado por: $userName';
  }

  @override
  String get feedbackFallbackName => 'Jugador';

  @override
  String get feedbackSent => 'Feedback enviado. ¡Gracias!';

  @override
  String get feedbackErrorSubmit =>
      'No se pudo enviar el feedback. Inténtalo de nuevo.';

  @override
  String get feedbackCategoryBug => 'Bug';

  @override
  String get feedbackCategoryIdea => 'Idea';

  @override
  String get feedbackCategoryOther => 'Otro';

  @override
  String get splashTitle => 'TYPE FAST';

  @override
  String get splashTagline => 'TECLEA. COMPITE. GANA.';

  @override
  String get splashStepFirebase => 'Firebase';

  @override
  String get splashStepHive => 'Almacenamiento local';

  @override
  String get splashStepAds => 'Publicidad';

  @override
  String get splashStepAudio => 'Sonido';

  @override
  String get splashStepSession => 'Sesión';

  @override
  String get shellTabHome => 'BATALLA';

  @override
  String get shellTabHistory => 'HISTORIAL';

  @override
  String get shellTabProfile => 'PERFIL';

  @override
  String get matchmakingHomeModeBastaTitle => 'Basta';

  @override
  String get matchmakingHomeModeBastaDescription =>
      'Completa cada categoría antes de que se acabe el tiempo.';

  @override
  String get roomEntryModeBastaTitle => 'Basta';

  @override
  String get roomEntryModeBastaDescription =>
      'Completa cada categoría antes de que se acabe el tiempo.';

  @override
  String get practiceConfigModeBastaTitle => 'Basta';

  @override
  String get practiceConfigModeBastaDescription =>
      'Practica escribir palabras por categoría, sin rival.';

  @override
  String get practiceConfigCategoriesTitle => 'Categorías';

  @override
  String get practiceConfigCategoryHint => 'Nueva categoría';

  @override
  String get practiceConfigEmptyCategoriesHint =>
      'Añade al menos una categoría';

  @override
  String get bastaDefaultCategoryAnimal => 'Animal';

  @override
  String get bastaDefaultCategoryCityOrCountry => 'País o ciudad';

  @override
  String get bastaDefaultCategoryFood => 'Comida';

  @override
  String get bastaDefaultCategoryName => 'Nombre';

  @override
  String get createRoomRoundsTitle => 'Rondas';

  @override
  String get createRoomCategoriesTitle => 'Categorías';

  @override
  String get createRoomCategoryHint => 'Nueva categoría';

  @override
  String get createRoomEmptyCategoriesHint => 'Añade al menos una categoría';

  @override
  String get lobbySettingRounds => 'Rondas';

  @override
  String get lobbySettingCategories => 'Categorías';

  @override
  String get bastaLetterTitle => 'Letra de la ronda';

  @override
  String get bastaLetterLabel => 'Letra';

  @override
  String get bastaLetterSpinPrompt => 'La ruleta elige la letra para todos';

  @override
  String get bastaLetterSpin => 'Girar';

  @override
  String get bastaLetterWaiting => 'Esperando tirada…';

  @override
  String bastaRoundLabel(int current, int total) {
    return 'Ronda $current/$total';
  }

  @override
  String get bastaGameStop => 'Parar';

  @override
  String get bastaGameStopHint => 'Termina la ronda para todos';

  @override
  String get bastaGameStopIncompleteHint =>
      'Completa todas las categorías para parar';

  @override
  String get bastaGameTimer => 'Tiempo';

  @override
  String bastaGameFilledCount(Object filled, Object total) {
    return '$filled/$total respondidas';
  }

  @override
  String get bastaGameNoCategories => 'Sin categorías en esta ronda';

  @override
  String get bastaGameInputHint => 'Escribe…';

  @override
  String get bastaCorrectionTitle => 'Corrección';

  @override
  String get bastaCorrectionSubtitle => 'Veta las palabras inválidas';

  @override
  String get bastaCorrectionRejected => 'Rechazada';

  @override
  String get bastaCorrectionFinish => 'Terminar corrección';

  @override
  String get bastaYouLabel => 'Tú';

  @override
  String get bastaResultTitle => 'Resultados';

  @override
  String get bastaResultDrawLabel => '¡Empate!';

  @override
  String get bastaResultNextRound => 'Siguiente ronda';

  @override
  String get bastaResultMarkReady => 'Marcar listo';

  @override
  String get bastaResultReadyDone => '¡Listo!';

  @override
  String bastaResultWaitingOthers(int done, int total) {
    return 'Esperando a los demás jugadores ($done/$total)';
  }

  @override
  String get bastaResultWaitingHost => 'Esperando al anfitrión…';

  @override
  String get bastaResultBackHome => 'Volver al menú';

  @override
  String bastaScorePoints(Object points) {
    return '$points pt';
  }

  @override
  String get bastaScoreTotal => 'Total';

  @override
  String get bastaScoreRound => 'Ronda';

  @override
  String get roomEntryHelpTooltip => 'Cómo jugar';

  @override
  String get gameRulesTitle => 'Cómo jugar';

  @override
  String get gameRulesObjectiveTitle => 'Objetivo';

  @override
  String get gameRulesHowToTitle => 'Cómo jugar';

  @override
  String get gameRulesRulesTitle => 'Reglas';

  @override
  String get gameRulesScoringTitle => 'Puntuación';

  @override
  String get gameRulesObjectiveSprint =>
      'Escribe la mayor cantidad de palabras antes de que se acabe el tiempo.';

  @override
  String get gameRulesHowToSprint =>
      '• Las palabras caen desde arriba.\n• Escribe para fijar la palabra activa.\n• Completa la palabra exacta para sumar 1 punto.\n• Si te equivocas, se recorta al prefijo válido.';

  @override
  String get gameRulesRulesSprint =>
      '• Tiempo configurable: 30, 60, 90, 120 s (180 s en LAN).\n• Todos juegan con la misma lista de palabras.\n• Gana quien tenga más puntos al terminar el tiempo.';

  @override
  String get gameRulesScoringSprint =>
      '• 1 punto por palabra completada.\n• WPM = (caracteres / 5) / minutos.\n• Precisión = (caracteres - errores) / caracteres.';

  @override
  String get gameRulesObjectiveDuel =>
      'Traduce más palabras que tu rival antes de que acabe el tiempo.';

  @override
  String get gameRulesHowToDuel =>
      '• Mira la palabra y escribe su traducción.\n• Pulsa Enter para validar y avanzar.\n• Si no la sabes, usa cambiar para saltarla.\n• Dirección configurable: ES → EN o EN → ES.';

  @override
  String get gameRulesRulesDuel =>
      '• Mismo set de palabras para todos (24 online, 20 en LAN).\n• Duración configurable: 30, 60, 90, 120 s.\n• La validación ignora mayúsculas, espacios y signos.';

  @override
  String get gameRulesScoringDuel =>
      '• 1 punto por acierto.\n• Empate: gana quien usó menos cambios.\n• Si persiste: gana mayor WPM.';

  @override
  String get gameRulesObjectiveBasta =>
      'Suma más puntos tras N rondas escribiendo una palabra por categoría con la letra sorteada.';

  @override
  String get gameRulesHowToBasta =>
      '• La ruleta elige una letra para todos.\n• Escribe una palabra por categoría que empiece con esa letra.\n• Completa todas y pulsa PARAR para cerrar la ronda.\n• Veta palabras inválidas en la corrección.';

  @override
  String get gameRulesRulesBasta =>
      '• PARAR solo funciona si completaste todo.\n• 60 s por ronda, 5 rondas por defecto (1 en práctica).\n• Vacías valen 0 y el veto por mayoría anula la palabra.';

  @override
  String get gameRulesScoringBasta =>
      '• Palabra única válida: 10 pts.\n• Palabra repetida: 5 pts cada uno.\n• Inválida, vetada o vacía: 0 pts.';
}
