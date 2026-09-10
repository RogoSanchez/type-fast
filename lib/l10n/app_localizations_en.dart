// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Type Fast';

  @override
  String get dialogOk => 'OK';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get dialogRetry => 'Retry';

  @override
  String get dialogClose => 'Close';

  @override
  String get dialogConfirm => 'Confirm';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get errorNoConnection => 'No connection. Check your internet.';

  @override
  String get authLoginErrorTitle => 'Couldn\'t sign in';

  @override
  String get authLoginMissingDataTitle => 'Missing information';

  @override
  String get authLoginEmptyEmailMessage => 'Type your email to sign in.';

  @override
  String get authLoginInvalidEmailTitle => 'Invalid email';

  @override
  String get authLoginInvalidEmailMessage =>
      'That email isn\'t in a valid format. Check it.';

  @override
  String get authLoginEmptyPasswordMessage => 'Type your password.';

  @override
  String get authLoginAuthenticating => 'Authenticating...';

  @override
  String get authLoginEmailLabel => 'Email';

  @override
  String get authLoginEmailHint => 'player@domain.com';

  @override
  String get authLoginPasswordLabel => 'Password';

  @override
  String get authLoginPasswordHint => '••••••••';

  @override
  String get authLoginButton => 'Sign in';

  @override
  String get authLoginGoogleButton => 'Continue with Google';

  @override
  String get authLoginGuestLink => 'Play as guest';

  @override
  String get authLoginCreateAccountLink => 'Don\'t have an account? Sign Up';

  @override
  String get authLoginTitle => 'Sign In';

  @override
  String get authSignUpTitle => 'Sign Up';

  @override
  String get authLoginForgotPasswordLink => 'Forgot your password?';

  @override
  String get authLoginTermsPrefix => 'By continuing you accept the';

  @override
  String get authLoginTermsLinkLabel => 'Terms and Conditions';

  @override
  String get authLoginTermsAndLabel => 'and';

  @override
  String get authLoginPrivacyLinkLabel => 'Privacy Policy';

  @override
  String get authForgotPasswordTitle => 'Reset password';

  @override
  String get authForgotPasswordSubtitle =>
      'Type your email and we\'ll send you a link to reset your password.';

  @override
  String get authForgotPasswordEmailHint => 'player@domain.com';

  @override
  String get authForgotPasswordEmptyEmailMessage => 'Type your email.';

  @override
  String get authForgotPasswordInvalidEmailMessage =>
      'That email isn\'t in a valid format.';

  @override
  String get authForgotPasswordSubmitButton => 'Send';

  @override
  String get authForgotPasswordSuccessTitle => 'Email sent';

  @override
  String get authForgotPasswordSuccessMessage =>
      'Check your inbox to reset your password.';

  @override
  String get authSignUpMissingNameMessage => 'Type a username.';

  @override
  String get authSignUpMissingDataTitle => 'Missing information';

  @override
  String get authSignUpMissingEmailMessage => 'Type your email.';

  @override
  String get authSignUpWeakPasswordTitle => 'Weak password';

  @override
  String get authSignUpWeakPasswordMessage =>
      'The password must be at least 6 characters long.';

  @override
  String get authSignUpEmptyConfirmMessage =>
      'Repeat the password to confirm it.';

  @override
  String get authSignUpMismatchTitle => 'Passwords don\'t match';

  @override
  String get authSignUpMismatchMessage =>
      'The passwords don\'t match. Check them and try again.';

  @override
  String get authSignUpErrorTitle => 'Error';

  @override
  String get authSignUpSubtitle => 'Pick a username and start competing.';

  @override
  String get authSignUpNameLabel => 'Username';

  @override
  String get authSignUpNameHint => 'Favorite name or nickname';

  @override
  String get authSignUpEmailLabel => 'Email';

  @override
  String get authSignUpEmailHint => 'user@email.com';

  @override
  String get authSignUpPasswordLabel => 'Password';

  @override
  String get authSignUpPasswordHint => 'at least 6 characters';

  @override
  String get authSignUpConfirmLabel => 'Repeat password';

  @override
  String get authSignUpConfirmHint => 'repeat your password';

  @override
  String get authSignUpMismatchInlineError => 'Passwords don\'t match';

  @override
  String get authSignUpSubmitButton => 'Create account';

  @override
  String get authSignUpLoginLink => 'Already have an account? Sign in';

  @override
  String get authErrorInvalidEmail => 'The email is not valid.';

  @override
  String get authErrorUserDisabled => 'The account has been disabled.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect credentials.';

  @override
  String get authErrorWrongPassword => 'Incorrect password.';

  @override
  String get authErrorEmailInUse =>
      'An account with that email already exists.';

  @override
  String get authErrorWeakPassword => 'The password is too weak.';

  @override
  String get authErrorTooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get authErrorNoConnection => 'No internet connection.';

  @override
  String get authErrorOperationNotAllowed => 'This operation is not allowed.';

  @override
  String get authErrorSignInFailed => 'Couldn\'t sign in. Try again.';

  @override
  String get authErrorGoogleNotConfigured =>
      'Couldn\'t sign in with Google: Google sign-in isn\'t configured in the Firebase console.';

  @override
  String get authErrorSignInFailedGoogle =>
      'Couldn\'t sign in with Google. Try again.';

  @override
  String get authErrorGoogleBlocked =>
      'We couldn\'t reach Google\'s servers. If your network blocks these services, try turning on a VPN and try again.';

  @override
  String get matchmakingHomeGreeting => 'FAST TYPER';

  @override
  String matchmakingHomeGreetingHello(Object name) {
    return 'HELLO, $name!';
  }

  @override
  String get matchmakingHomeSelectMode => 'SELECT A MODE';

  @override
  String get matchmakingHomeModeSprintTitle => 'Countdown';

  @override
  String get matchmakingHomeModeDuelTitle => 'Duel';

  @override
  String get matchmakingHomeModeDuelTag => 'Translate';

  @override
  String get matchmakingHomeModeSprintDescription =>
      'Type as many words as you can in Time.';

  @override
  String get matchmakingHomeModeDuelDescription =>
      'Translation duel. See the word and type it in the other language.';

  @override
  String get roomEntryModeSprintTitle => 'Sprint Time';

  @override
  String get roomEntryModeDuelTitle => 'Duel';

  @override
  String get roomEntryModeSprintDescription =>
      'Complete as many words as possible in Time.';

  @override
  String get roomEntryModeDuelDescription =>
      'Translation duel: see the word and type it in the other language.';

  @override
  String get roomEntryCreateRoom => 'CREATE ROOM';

  @override
  String get roomEntryJoinRoom => 'Join Room';

  @override
  String get roomEntryPracticeSinglePlayer => 'Practice (single player)';

  @override
  String get lobbyRoomNotSpecified => 'Room not specified';

  @override
  String get lobbyOpenFromValidRoom => 'Open this screen from a valid room.';

  @override
  String get lobbyRoomLoadError => 'Could not load the room';

  @override
  String get lobbyCheckConnectionRetry =>
      'Check your connection and try again.';

  @override
  String get lobbyLoadingRoom => 'LOADING ROOM…';

  @override
  String get lobbyRoomClosed => 'The room was closed';

  @override
  String get lobbyRoomClosedMessage =>
      'The host closed it or it no longer exists.';

  @override
  String get lobbyStartingMatch => 'PREPARING MATCH…';

  @override
  String get lobbyBackToHome => 'Back to home';

  @override
  String get lobbyHostReconnecting => 'HOST DISCONNECTED';

  @override
  String lobbyHostReconnectingMessage(int seconds) {
    return 'The host lost connection. Reconnecting… (${seconds}s)';
  }

  @override
  String get homeRecoverRoomTitle => 'Open room found';

  @override
  String homeRecoverRoomMessage(int seconds) {
    return 'Do you want to recover it? (${seconds}s)';
  }

  @override
  String get homeRecoverRoomYes => 'Recover';

  @override
  String get homeRecoverRoomNo => 'Close';

  @override
  String get homeRecoverRoomGone => 'The room is no longer available';

  @override
  String get lobbyWaitingRivals => 'WAITING FOR RIVALS…';

  @override
  String lobbyPlayersCount(Object maxPlayers, Object players) {
    return 'PLAYERS  $players/$maxPlayers';
  }

  @override
  String get lobbyLeaveRoom => 'Leave room';

  @override
  String get lobbyHostWaitingPlayers => 'WAITING FOR PLAYERS… (MINIMUM 2)';

  @override
  String get lobbyAllMustBeReady =>
      'EVERYONE MUST MARK THEMSELVES READY TO START';

  @override
  String get lobbyRoomSettingsTitle => 'ROOM SETTINGS';

  @override
  String get lobbySettingTimer => 'Timer';

  @override
  String get lobbySettingVisibility => 'Visibility';

  @override
  String get lobbyVisibilityPublic => 'Public';

  @override
  String get lobbyVisibilityPrivate => 'Private';

  @override
  String get lobbySettingTranslation => 'Translation';

  @override
  String get lobbySettingCategory => 'Category';

  @override
  String get lobbyCategoryAll => 'All';

  @override
  String get lobbySettingPlayers => 'Players';

  @override
  String get lobbyEditSettings => 'Edit settings';

  @override
  String get lobbyStartMatch => 'Start match';

  @override
  String get lobbyReadyLabel => 'Ready!';

  @override
  String get lobbyNotReadyLabel => 'I\'m ready';

  @override
  String get lobbyWaitingForHost => 'WAITING FOR THE HOST TO START THE MATCH';

  @override
  String get lobbyMarkReadyPrompt => 'MARK READY WHEN YOU ARE PREPARED';

  @override
  String get hostDisconnected => 'HOST DISCONNECTED';

  @override
  String hostDisconnectedMessage(int seconds) {
    return 'The host lost connection mid-match. Leaving… (${seconds}s)';
  }

  @override
  String get lobbyHostBadge => 'HOST';

  @override
  String get lobbyYouBadge => 'YOU';

  @override
  String get lobbyReadyStatus => 'READY';

  @override
  String get lobbyWaitingStatus => 'WAITING…';

  @override
  String lobbyRoomCode(Object code) {
    return 'ROOM: $code';
  }

  @override
  String get createRoomEditTitle => 'EDIT ROOM';

  @override
  String get createRoomCreateTitle => 'Create room';

  @override
  String get createRoomPlayersTitle => 'Players';

  @override
  String get createRoomPlayersRangeHint =>
      'ROOMS OF 2 TO 8 PLAYERS IN THE SAME MATCH';

  @override
  String get createRoomTimerTitle => 'Match time';

  @override
  String get createRoomDirectionTitle => 'Translation direction';

  @override
  String get createRoomDirectionEsToEn => 'ES → EN';

  @override
  String get createRoomDirectionEnToEs => 'EN → ES';

  @override
  String get createRoomCategoryTitle => 'Category';

  @override
  String get createRoomLoadingCategories => 'LOADING CATEGORIES…';

  @override
  String get createRoomCategoryAll => 'All';

  @override
  String get createRoomVisibilityTitle => 'Visibility';

  @override
  String get createRoomVisibilityPrivate => 'Private';

  @override
  String get createRoomVisibilityPublic => 'Public';

  @override
  String get createRoomVisibilityPrivateHint =>
      'PRIVATE ROOMS CAN ONLY BE OPENED WITH THE 4-CHARACTER CODE';

  @override
  String get createRoomSaving => 'Saving…';

  @override
  String get createRoomCreating => 'Creating room…';

  @override
  String get createRoomSaveChanges => 'Save changes';

  @override
  String get joinRoomTitle => 'Join a room';

  @override
  String get joinRoomModeSprintTitle => 'Sprint';

  @override
  String get joinRoomModeDuelTitle => 'Translation duel';

  @override
  String get joinRoomModeSprintDescription =>
      'Complete as many words as possible in a minute.';

  @override
  String get joinRoomModeDuelDescription =>
      'Look at the word and type its translation into the opposite language.';

  @override
  String get joinRoomCodeInputHint => 'XXXX';

  @override
  String get joinRoomJoining => 'Joining…';

  @override
  String get joinRoomJoin => 'Join';

  @override
  String get joinRoomCodeHint =>
      'ASK YOUR RIVAL FOR THE 4-CHARACTER CODE OR JOIN A PUBLIC ROOM.';

  @override
  String get joinRoomNeedCode => 'Enter the 4-character code';

  @override
  String get joinRoomPublicRoomsTitle => 'PUBLIC ROOMS';

  @override
  String get joinRoomModeDuelTag => 'DUEL';

  @override
  String get joinRoomModeSprintTag => 'SPRINT';

  @override
  String get joinRoomPublicRoomsError => 'COULD NOT LOAD THE PUBLIC ROOMS';

  @override
  String joinRoomRoomMetaLine(Object mode, Object seconds) {
    return '${seconds}S · $mode';
  }

  @override
  String get joinRoomEmptyPublicRooms => 'NO PUBLIC ROOMS RIGHT NOW';

  @override
  String get joinRoomEmptyPublicRoomsHint =>
      'CREATE A ROOM OR SHARE YOUR CODE WITH A RIVAL.';

  @override
  String get practiceConfigTitle => 'Practice setup';

  @override
  String get practiceConfigModeSprintTitle => 'Sprint';

  @override
  String get practiceConfigModeDuelTitle => 'Translation duel';

  @override
  String get practiceConfigModeSprintDescription =>
      'Practice words only, no rival.';

  @override
  String get practiceConfigModeDuelDescription =>
      'Practice translations only, no rival.';

  @override
  String get practiceConfigTimerTitle => 'Match time';

  @override
  String get practiceConfigDirectionTitle => 'Translation direction';

  @override
  String get practiceConfigDirectionEsToEn => 'ES → EN';

  @override
  String get practiceConfigDirectionEnToEs => 'EN → ES';

  @override
  String get practiceConfigCategoryTitle => 'Category';

  @override
  String get practiceConfigLoadingCategories => 'LOADING CATEGORIES…';

  @override
  String get practiceConfigCategoryAll => 'All';

  @override
  String get practiceConfigStart => 'Start practice';

  @override
  String get practiceResultScoreHitsLabel => 'HITS';

  @override
  String get practiceResultScoreWordsLabel => 'WORDS';

  @override
  String get practiceResultGoodPractice => 'GREAT PRACTICE!';

  @override
  String get practiceResultWpmLabel => 'WPM';

  @override
  String get practiceResultAccuracyLabel => 'ACCURACY';

  @override
  String get practiceResultPlayAgain => 'Play again';

  @override
  String get practiceResultBackToMenu => 'Back to menu';

  @override
  String get sprintScreenClassification => 'Rankings';

  @override
  String sprintScreenTimeLeft(Object seconds) {
    return '${seconds}s Left';
  }

  @override
  String sprintScreenRivalProgress(Object percent) {
    return '$percent%';
  }

  @override
  String get sprintScreenReopenKeyboard => 'Type';

  @override
  String liveOpponentRowPercent(Object percent) {
    return '$percent%';
  }

  @override
  String get dangerZoneLabel => 'DANGER ZONE';

  @override
  String get sprintResultWordsLabel => 'Words';

  @override
  String get sprintResultHitsLabel => 'Hits';

  @override
  String get sprintResultWpmLabel => 'WPM';

  @override
  String get sprintResultPrecisionLabel => 'Accuracy';

  @override
  String get sprintResultVictoryTitle => 'VICTORY!';

  @override
  String get sprintResultDefeatTitle => 'DEFEAT';

  @override
  String get sprintResultDrawTitle => 'DRAW!';

  @override
  String get sprintResultWonSummary => 'You destroyed the keyboard';

  @override
  String get sprintResultLostSummary => 'Not your day, this time was for';

  @override
  String get sprintResultDrawSummary => 'Dead even against';

  @override
  String get sprintResultBackToMenu => 'Back to menu';

  @override
  String get resultPodiumRowPoints => 'PTS';

  @override
  String get duelWaitingPlayers => 'WAITING FOR PLAYERS TO FINISH';

  @override
  String get duelTitle => 'DUEL';

  @override
  String duelTimer(Object timeLeft) {
    return '00:$timeLeft';
  }

  @override
  String duelRound(Object current, Object total) {
    return 'ROUND $current/$total';
  }

  @override
  String get duelNoWords => 'NO WORDS';

  @override
  String get duelInputHint => 'Type the translation…';

  @override
  String duelSkipCount(Object skips) {
    return 'Change word ($skips)';
  }

  @override
  String get duelDontKnow => 'I don\'t know it · change';

  @override
  String duelOppRowPoints(Object score) {
    return '$score pts';
  }

  @override
  String get profileTitle => 'PROFILE MANAGER';

  @override
  String get settingsTitle => 'General settings';

  @override
  String get settingsNameUpdated => 'Name updated';

  @override
  String settingsError(Object error) {
    return 'Error: $error';
  }

  @override
  String get settingsDisplayName => 'Display name';

  @override
  String get settingsSaveName => 'Save name';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsSoundEffectsSubtitle =>
      'Enable or disable the app\'s sounds.';

  @override
  String get settingsSession => 'Session';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteConfirm =>
      'Your cloud profile and local data will be deleted. This cannot be undone. Continue?';

  @override
  String get settingsDeleteNeedsLogin =>
      'For security, sign in again and try once more.';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSpanish => 'Spanish';

  @override
  String get settingsLanguageSerbian => 'Serbian';

  @override
  String get settingsLocalDataNotice =>
      'Profile preferences like language or sounds is stored locally on this device.';

  @override
  String profileError(Object error) {
    return 'Error: $error';
  }

  @override
  String get profileGuestAccount => 'GUEST ACCOUNT';

  @override
  String get profileConnectedAccount => 'CONNECTED ACCOUNT';

  @override
  String get profileSettingsSubtitle => 'Name, sound and session';

  @override
  String get profileChangeIcon => 'Change icon';

  @override
  String get profileChooseAvatar => 'Choose your avatar';

  @override
  String get profileGlobalStatsSubtitle => 'WPM, accuracy and wins';

  @override
  String get profileFeedback => 'Feedback';

  @override
  String get profileFeedbackSubtitle => 'Send us your opinion';

  @override
  String get profileDefaultName => 'Player';

  @override
  String avatarPickerError(Object error) {
    return 'Error: $error';
  }

  @override
  String get avatarPickerUpdated => 'Icon updated';

  @override
  String avatarLocked(Object price) {
    return '🔒 $price';
  }

  @override
  String get avatarBuyConfirmTitle => 'Buy avatar';

  @override
  String avatarBuyConfirmBody(Object coins, Object price) {
    return 'This avatar costs $price coins. You have $coins. Do you want to buy it?';
  }

  @override
  String get avatarPurchaseInsufficientCoins =>
      'You don\'t have enough coins. Watch an ad to earn more.';

  @override
  String get avatarPurchaseSuccess => 'Avatar unlocked!';

  @override
  String get avatarPurchaseError => 'Couldn\'t buy the avatar. Try again.';

  @override
  String get lanConnectionLost => 'Connection lost';

  @override
  String watchAdForCoins(Object coins) {
    return 'Watch ad: +$coins coins';
  }

  @override
  String watchAdRewardEarned(Object coins) {
    return 'You earned $coins coins!';
  }

  @override
  String get watchAdNotReady =>
      'No ad available right now. Try again in a few seconds.';

  @override
  String get avatarCategoryRobots => 'Robots';

  @override
  String get avatarCategoryCriaturas => 'Critters';

  @override
  String get avatarCategoryPixel => 'Pixel';

  @override
  String get avatarCategoryEmojis => 'Emojis';

  @override
  String get globalStatsTitle => 'Global statistics';

  @override
  String globalStatsError(Object error) {
    return 'Error: $error';
  }

  @override
  String get globalStatsTotalGames => 'Total games';

  @override
  String get globalStatsWins => 'Wins';

  @override
  String get globalStatsAverageWpm => 'Average WPM';

  @override
  String get globalStatsBestWpm => 'Best WPM';

  @override
  String get globalStatsAverageAccuracy => 'Average accuracy';

  @override
  String get historyTitle => 'HISTORY';

  @override
  String historyError(Object error) {
    return 'Error: $error';
  }

  @override
  String get historyInfoHelper =>
      'Data associated with the games history is stored locally on this device.';

  @override
  String get matchCardSprintMode => 'Sprint 60s';

  @override
  String get matchCardDuelMode => 'Duel';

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
  String get emptyHistoryTitle => 'NO MATCHES YET';

  @override
  String get emptyHistorySubtitle =>
      'YOUR MATCHES WILL SHOW UP HERE WHEN YOU FINISH ONE.';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackTitleSending => 'Sending…';

  @override
  String get feedbackHeaderTitle => 'REPORT A PROBLEM';

  @override
  String get feedbackHeaderSubtitle =>
      'TELL US WHAT HAPPENED AND WE\'LL REVIEW IT';

  @override
  String get feedbackTypeLabel => 'TYPE';

  @override
  String get feedbackProblemLabel => 'THE PROBLEM';

  @override
  String get feedbackMessageHint => 'Describe the problem…';

  @override
  String feedbackReportedBy(Object userName) {
    return 'Reported by: $userName';
  }

  @override
  String get feedbackFallbackName => 'Player';

  @override
  String get feedbackSent => 'Feedback sent. Thanks!';

  @override
  String get feedbackErrorSubmit =>
      'Couldn\'t send feedback. Please try again.';

  @override
  String get feedbackCategoryBug => 'Bug';

  @override
  String get feedbackCategoryIdea => 'Idea';

  @override
  String get feedbackCategoryOther => 'Other';

  @override
  String get splashTitle => 'TYPE FAST';

  @override
  String get splashTagline => 'TYPE. COMPETE. WIN.';

  @override
  String get splashStepFirebase => 'Firebase';

  @override
  String get splashStepHive => 'Local storage';

  @override
  String get splashStepAds => 'Ads';

  @override
  String get splashStepAudio => 'Audio';

  @override
  String get splashStepSession => 'Session';

  @override
  String get shellTabHome => 'Battle';

  @override
  String get shellTabHistory => 'History';

  @override
  String get shellTabProfile => 'Profile';

  @override
  String get matchmakingHomeModeBastaTitle => 'Basta';

  @override
  String get matchmakingHomeModeBastaDescription =>
      'Complete each category before time runs out.';

  @override
  String get roomEntryModeBastaTitle => 'Basta';

  @override
  String get roomEntryModeBastaDescription =>
      'Complete each category before the clock runs out.';

  @override
  String get practiceConfigModeBastaTitle => 'Basta';

  @override
  String get practiceConfigModeBastaDescription =>
      'Practice writing words for each category, no rival.';

  @override
  String get practiceConfigCategoriesTitle => 'Categories';

  @override
  String get practiceConfigCategoryHint => 'New category';

  @override
  String get practiceConfigEmptyCategoriesHint => 'Add at least one category';

  @override
  String get bastaDefaultCategoryAnimal => 'Animal';

  @override
  String get bastaDefaultCategoryCityOrCountry => 'City or country';

  @override
  String get bastaDefaultCategoryFood => 'Food';

  @override
  String get bastaDefaultCategoryName => 'Name';

  @override
  String get createRoomRoundsTitle => 'Rounds';

  @override
  String get createRoomCategoriesTitle => 'Categories';

  @override
  String get createRoomCategoryHint => 'New category';

  @override
  String get createRoomEmptyCategoriesHint => 'Add at least one category';

  @override
  String get lobbySettingRounds => 'Rounds';

  @override
  String get lobbySettingCategories => 'Categories';

  @override
  String get bastaLetterTitle => 'Round letter';

  @override
  String get bastaLetterLabel => 'Letter';

  @override
  String get bastaLetterSpinPrompt =>
      'Spin the wheel to pick the letter for everyone';

  @override
  String get bastaLetterSpin => 'Spin';

  @override
  String get bastaLetterWaiting => 'Waiting for the spin…';

  @override
  String bastaRoundLabel(int current, int total) {
    return 'Round $current/$total';
  }

  @override
  String get bastaGameStop => 'Stop';

  @override
  String get bastaGameStopHint => 'Ends the round for everyone';

  @override
  String get bastaGameStopIncompleteHint => 'Complete every category to stop';

  @override
  String get bastaGameTimer => 'Time';

  @override
  String bastaGameFilledCount(Object filled, Object total) {
    return '$filled/$total answered';
  }

  @override
  String get bastaGameNoCategories => 'No categories this round';

  @override
  String get bastaGameInputHint => 'Type…';

  @override
  String get bastaCorrectionTitle => 'Correction';

  @override
  String get bastaCorrectionSubtitle => 'Veto invalid words';

  @override
  String get bastaCorrectionRejected => 'Rejected';

  @override
  String get bastaCorrectionFinish => 'Finish correction';

  @override
  String get bastaYouLabel => 'You';

  @override
  String get bastaResultTitle => 'Results';

  @override
  String get bastaResultDrawLabel => 'It\'s a draw!';

  @override
  String get bastaResultNextRound => 'Next round';

  @override
  String get bastaResultMarkReady => 'Mark ready';

  @override
  String get bastaResultReadyDone => 'Ready!';

  @override
  String bastaResultWaitingOthers(int done, int total) {
    return 'Waiting for the other players ($done/$total)';
  }

  @override
  String get bastaResultWaitingHost => 'Waiting for the host…';

  @override
  String get bastaResultBackHome => 'Back to menu';

  @override
  String bastaScorePoints(Object points) {
    return '$points pts';
  }

  @override
  String get bastaScoreTotal => 'Total';

  @override
  String get bastaScoreRound => 'Round';

  @override
  String get roomEntryHelpTooltip => 'How to play';

  @override
  String get gameRulesTitle => 'How to play';

  @override
  String get gameRulesObjectiveTitle => 'Goal';

  @override
  String get gameRulesHowToTitle => 'How to play';

  @override
  String get gameRulesRulesTitle => 'Rules';

  @override
  String get gameRulesScoringTitle => 'Scoring';

  @override
  String get gameRulesObjectiveSprint =>
      'Type as many words as you can before time runs out.';

  @override
  String get gameRulesHowToSprint =>
      '• Words fall from the top.\n• Type to lock the active word.\n• Complete the exact word to score 1 point.\n• A mistake trims back to the valid prefix.';

  @override
  String get gameRulesRulesSprint =>
      '• Configurable time: 30, 60, 90, 120 s (180 s on LAN).\n• Everyone plays the same word list.\n• Highest score when time ends wins.';

  @override
  String get gameRulesScoringSprint =>
      '• 1 point per completed word.\n• WPM = (chars / 5) / minutes.\n• Accuracy = (chars - errors) / chars.';

  @override
  String get gameRulesObjectiveDuel =>
      'Translate more words than your rival before time runs out.';

  @override
  String get gameRulesHowToDuel =>
      '• Look at the word and type its translation.\n• Press Enter to confirm and move on.\n• Use change to skip one you don\'t know.\n• Configurable direction: ES → EN or EN → ES.';

  @override
  String get gameRulesRulesDuel =>
      '• Same word set for everyone (24 online, 20 on LAN).\n• Configurable duration: 30, 60, 90, 120 s.\n• Checks ignore case, spaces and punctuation.';

  @override
  String get gameRulesScoringDuel =>
      '• 1 point per hit.\n• Tie: fewest skips wins.\n• Then: highest WPM wins.';

  @override
  String get gameRulesObjectiveBasta =>
      'Score the most points after N rounds by writing one word per category with the drawn letter.';

  @override
  String get gameRulesHowToBasta =>
      '• The wheel picks one letter for everyone.\n• Write one word per category starting with it.\n• Fill everything and hit STOP to close the round.\n• Veto invalid words in correction.';

  @override
  String get gameRulesRulesBasta =>
      '• STOP only works when everything is filled.\n• 60 s per round, 5 rounds by default (1 in practice).\n• Empty is 0 and majority veto voids the word.';

  @override
  String get gameRulesScoringBasta =>
      '• Unique valid word: 10 pts.\n• Repeated word: 5 pts each.\n• Invalid, vetoed or empty: 0 pts.';
}
