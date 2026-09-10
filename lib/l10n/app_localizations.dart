import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_sr.dart';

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
    Locale('es'),
    Locale('sr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Type Fast'**
  String get appTitle;

  /// No description provided for @dialogOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dialogOk;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @dialogRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dialogRetry;

  /// No description provided for @dialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dialogClose;

  /// No description provided for @dialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get dialogConfirm;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet.'**
  String get errorNoConnection;

  /// No description provided for @authLoginErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in'**
  String get authLoginErrorTitle;

  /// No description provided for @authLoginMissingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing information'**
  String get authLoginMissingDataTitle;

  /// No description provided for @authLoginEmptyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your email to sign in.'**
  String get authLoginEmptyEmailMessage;

  /// No description provided for @authLoginInvalidEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get authLoginInvalidEmailTitle;

  /// No description provided for @authLoginInvalidEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'That email isn\'t in a valid format. Check it.'**
  String get authLoginInvalidEmailMessage;

  /// No description provided for @authLoginEmptyPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your password.'**
  String get authLoginEmptyPasswordMessage;

  /// No description provided for @authLoginAuthenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating...'**
  String get authLoginAuthenticating;

  /// No description provided for @authLoginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authLoginEmailLabel;

  /// No description provided for @authLoginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'player@domain.com'**
  String get authLoginEmailHint;

  /// No description provided for @authLoginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authLoginPasswordLabel;

  /// No description provided for @authLoginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get authLoginPasswordHint;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginButton;

  /// No description provided for @authLoginGoogleButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authLoginGoogleButton;

  /// No description provided for @authLoginGuestLink.
  ///
  /// In en, this message translates to:
  /// **'Play as guest'**
  String get authLoginGuestLink;

  /// No description provided for @authLoginCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get authLoginCreateAccountLink;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authLoginTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUpTitle;

  /// No description provided for @authLoginForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authLoginForgotPasswordLink;

  /// No description provided for @authLoginTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you accept the'**
  String get authLoginTermsPrefix;

  /// No description provided for @authLoginTermsLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get authLoginTermsLinkLabel;

  /// No description provided for @authLoginTermsAndLabel.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get authLoginTermsAndLabel;

  /// No description provided for @authLoginPrivacyLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authLoginPrivacyLinkLabel;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type your email and we\'ll send you a link to reset your password.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authForgotPasswordEmailHint.
  ///
  /// In en, this message translates to:
  /// **'player@domain.com'**
  String get authForgotPasswordEmailHint;

  /// No description provided for @authForgotPasswordEmptyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your email.'**
  String get authForgotPasswordEmptyEmailMessage;

  /// No description provided for @authForgotPasswordInvalidEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'That email isn\'t in a valid format.'**
  String get authForgotPasswordInvalidEmailMessage;

  /// No description provided for @authForgotPasswordSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get authForgotPasswordSubmitButton;

  /// No description provided for @authForgotPasswordSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get authForgotPasswordSuccessTitle;

  /// No description provided for @authForgotPasswordSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox to reset your password.'**
  String get authForgotPasswordSuccessMessage;

  /// No description provided for @authSignUpMissingNameMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a username.'**
  String get authSignUpMissingNameMessage;

  /// No description provided for @authSignUpMissingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing information'**
  String get authSignUpMissingDataTitle;

  /// No description provided for @authSignUpMissingEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your email.'**
  String get authSignUpMissingEmailMessage;

  /// No description provided for @authSignUpWeakPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak password'**
  String get authSignUpWeakPasswordTitle;

  /// No description provided for @authSignUpWeakPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'The password must be at least 6 characters long.'**
  String get authSignUpWeakPasswordMessage;

  /// No description provided for @authSignUpEmptyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password to confirm it.'**
  String get authSignUpEmptyConfirmMessage;

  /// No description provided for @authSignUpMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get authSignUpMismatchTitle;

  /// No description provided for @authSignUpMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match. Check them and try again.'**
  String get authSignUpMismatchMessage;

  /// No description provided for @authSignUpErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get authSignUpErrorTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a username and start competing.'**
  String get authSignUpSubtitle;

  /// No description provided for @authSignUpNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authSignUpNameLabel;

  /// No description provided for @authSignUpNameHint.
  ///
  /// In en, this message translates to:
  /// **'Favorite name or nickname'**
  String get authSignUpNameHint;

  /// No description provided for @authSignUpEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authSignUpEmailLabel;

  /// No description provided for @authSignUpEmailHint.
  ///
  /// In en, this message translates to:
  /// **'user@email.com'**
  String get authSignUpEmailHint;

  /// No description provided for @authSignUpPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authSignUpPasswordLabel;

  /// No description provided for @authSignUpPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'at least 6 characters'**
  String get authSignUpPasswordHint;

  /// No description provided for @authSignUpConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get authSignUpConfirmLabel;

  /// No description provided for @authSignUpConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'repeat your password'**
  String get authSignUpConfirmHint;

  /// No description provided for @authSignUpMismatchInlineError.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get authSignUpMismatchInlineError;

  /// No description provided for @authSignUpSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpSubmitButton;

  /// No description provided for @authSignUpLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authSignUpLoginLink;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email is not valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'The account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect credentials.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with that email already exists.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authErrorNoConnection;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This operation is not allowed.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Try again.'**
  String get authErrorSignInFailed;

  /// No description provided for @authErrorGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google: Google sign-in isn\'t configured in the Firebase console.'**
  String get authErrorGoogleNotConfigured;

  /// No description provided for @authErrorSignInFailedGoogle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Try again.'**
  String get authErrorSignInFailedGoogle;

  /// Shown when Firebase Auth fails because Google/Firebase domains are unreachable while general internet access works (e.g. ISP-level blocking).
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Google\'s servers. If your network blocks these services, try turning on a VPN and try again.'**
  String get authErrorGoogleBlocked;

  /// No description provided for @matchmakingHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'FAST TYPER'**
  String get matchmakingHomeGreeting;

  /// No description provided for @matchmakingHomeGreetingHello.
  ///
  /// In en, this message translates to:
  /// **'HELLO, {name}!'**
  String matchmakingHomeGreetingHello(Object name);

  /// No description provided for @matchmakingHomeSelectMode.
  ///
  /// In en, this message translates to:
  /// **'SELECT A MODE'**
  String get matchmakingHomeSelectMode;

  /// No description provided for @matchmakingHomeModeSprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get matchmakingHomeModeSprintTitle;

  /// No description provided for @matchmakingHomeModeDuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Duel'**
  String get matchmakingHomeModeDuelTitle;

  /// No description provided for @matchmakingHomeModeDuelTag.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get matchmakingHomeModeDuelTag;

  /// No description provided for @matchmakingHomeModeSprintDescription.
  ///
  /// In en, this message translates to:
  /// **'Type as many words as you can in Time.'**
  String get matchmakingHomeModeSprintDescription;

  /// No description provided for @matchmakingHomeModeDuelDescription.
  ///
  /// In en, this message translates to:
  /// **'Translation duel. See the word and type it in the other language.'**
  String get matchmakingHomeModeDuelDescription;

  /// No description provided for @roomEntryModeSprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Sprint Time'**
  String get roomEntryModeSprintTitle;

  /// No description provided for @roomEntryModeDuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Duel'**
  String get roomEntryModeDuelTitle;

  /// No description provided for @roomEntryModeSprintDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete as many words as possible in Time.'**
  String get roomEntryModeSprintDescription;

  /// No description provided for @roomEntryModeDuelDescription.
  ///
  /// In en, this message translates to:
  /// **'Translation duel: see the word and type it in the other language.'**
  String get roomEntryModeDuelDescription;

  /// No description provided for @roomEntryCreateRoom.
  ///
  /// In en, this message translates to:
  /// **'CREATE ROOM'**
  String get roomEntryCreateRoom;

  /// No description provided for @roomEntryJoinRoom.
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get roomEntryJoinRoom;

  /// No description provided for @roomEntryPracticeSinglePlayer.
  ///
  /// In en, this message translates to:
  /// **'Practice (single player)'**
  String get roomEntryPracticeSinglePlayer;

  /// No description provided for @lobbyRoomNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Room not specified'**
  String get lobbyRoomNotSpecified;

  /// No description provided for @lobbyOpenFromValidRoom.
  ///
  /// In en, this message translates to:
  /// **'Open this screen from a valid room.'**
  String get lobbyOpenFromValidRoom;

  /// No description provided for @lobbyRoomLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the room'**
  String get lobbyRoomLoadError;

  /// No description provided for @lobbyCheckConnectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get lobbyCheckConnectionRetry;

  /// No description provided for @lobbyLoadingRoom.
  ///
  /// In en, this message translates to:
  /// **'LOADING ROOM…'**
  String get lobbyLoadingRoom;

  /// No description provided for @lobbyRoomClosed.
  ///
  /// In en, this message translates to:
  /// **'The room was closed'**
  String get lobbyRoomClosed;

  /// No description provided for @lobbyRoomClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'The host closed it or it no longer exists.'**
  String get lobbyRoomClosedMessage;

  /// No description provided for @lobbyStartingMatch.
  ///
  /// In en, this message translates to:
  /// **'PREPARING MATCH…'**
  String get lobbyStartingMatch;

  /// No description provided for @lobbyBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get lobbyBackToHome;

  /// No description provided for @lobbyHostReconnecting.
  ///
  /// In en, this message translates to:
  /// **'HOST DISCONNECTED'**
  String get lobbyHostReconnecting;

  /// No description provided for @lobbyHostReconnectingMessage.
  ///
  /// In en, this message translates to:
  /// **'The host lost connection. Reconnecting… ({seconds}s)'**
  String lobbyHostReconnectingMessage(int seconds);

  /// No description provided for @homeRecoverRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Open room found'**
  String get homeRecoverRoomTitle;

  /// No description provided for @homeRecoverRoomMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to recover it? ({seconds}s)'**
  String homeRecoverRoomMessage(int seconds);

  /// No description provided for @homeRecoverRoomYes.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get homeRecoverRoomYes;

  /// No description provided for @homeRecoverRoomNo.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get homeRecoverRoomNo;

  /// No description provided for @homeRecoverRoomGone.
  ///
  /// In en, this message translates to:
  /// **'The room is no longer available'**
  String get homeRecoverRoomGone;

  /// No description provided for @lobbyWaitingRivals.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR RIVALS…'**
  String get lobbyWaitingRivals;

  /// No description provided for @lobbyPlayersCount.
  ///
  /// In en, this message translates to:
  /// **'PLAYERS  {players}/{maxPlayers}'**
  String lobbyPlayersCount(Object maxPlayers, Object players);

  /// No description provided for @lobbyLeaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get lobbyLeaveRoom;

  /// No description provided for @lobbyHostWaitingPlayers.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR PLAYERS… (MINIMUM 2)'**
  String get lobbyHostWaitingPlayers;

  /// No description provided for @lobbyAllMustBeReady.
  ///
  /// In en, this message translates to:
  /// **'EVERYONE MUST MARK THEMSELVES READY TO START'**
  String get lobbyAllMustBeReady;

  /// No description provided for @lobbyRoomSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'ROOM SETTINGS'**
  String get lobbyRoomSettingsTitle;

  /// No description provided for @lobbySettingTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get lobbySettingTimer;

  /// No description provided for @lobbySettingVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get lobbySettingVisibility;

  /// No description provided for @lobbyVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get lobbyVisibilityPublic;

  /// No description provided for @lobbyVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get lobbyVisibilityPrivate;

  /// No description provided for @lobbySettingTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get lobbySettingTranslation;

  /// No description provided for @lobbySettingCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get lobbySettingCategory;

  /// No description provided for @lobbyCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get lobbyCategoryAll;

  /// No description provided for @lobbySettingPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get lobbySettingPlayers;

  /// No description provided for @lobbyEditSettings.
  ///
  /// In en, this message translates to:
  /// **'Edit settings'**
  String get lobbyEditSettings;

  /// No description provided for @lobbyStartMatch.
  ///
  /// In en, this message translates to:
  /// **'Start match'**
  String get lobbyStartMatch;

  /// No description provided for @lobbyReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready!'**
  String get lobbyReadyLabel;

  /// No description provided for @lobbyNotReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'I\'m ready'**
  String get lobbyNotReadyLabel;

  /// No description provided for @lobbyWaitingForHost.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR THE HOST TO START THE MATCH'**
  String get lobbyWaitingForHost;

  /// No description provided for @lobbyMarkReadyPrompt.
  ///
  /// In en, this message translates to:
  /// **'MARK READY WHEN YOU ARE PREPARED'**
  String get lobbyMarkReadyPrompt;

  /// No description provided for @hostDisconnected.
  ///
  /// In en, this message translates to:
  /// **'HOST DISCONNECTED'**
  String get hostDisconnected;

  /// No description provided for @hostDisconnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'The host lost connection mid-match. Leaving… ({seconds}s)'**
  String hostDisconnectedMessage(int seconds);

  /// No description provided for @lobbyHostBadge.
  ///
  /// In en, this message translates to:
  /// **'HOST'**
  String get lobbyHostBadge;

  /// No description provided for @lobbyYouBadge.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get lobbyYouBadge;

  /// No description provided for @lobbyReadyStatus.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get lobbyReadyStatus;

  /// No description provided for @lobbyWaitingStatus.
  ///
  /// In en, this message translates to:
  /// **'WAITING…'**
  String get lobbyWaitingStatus;

  /// No description provided for @lobbyRoomCode.
  ///
  /// In en, this message translates to:
  /// **'ROOM: {code}'**
  String lobbyRoomCode(Object code);

  /// No description provided for @createRoomEditTitle.
  ///
  /// In en, this message translates to:
  /// **'EDIT ROOM'**
  String get createRoomEditTitle;

  /// No description provided for @createRoomCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create room'**
  String get createRoomCreateTitle;

  /// No description provided for @createRoomPlayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get createRoomPlayersTitle;

  /// No description provided for @createRoomPlayersRangeHint.
  ///
  /// In en, this message translates to:
  /// **'ROOMS OF 2 TO 8 PLAYERS IN THE SAME MATCH'**
  String get createRoomPlayersRangeHint;

  /// No description provided for @createRoomTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Match time'**
  String get createRoomTimerTitle;

  /// No description provided for @createRoomDirectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation direction'**
  String get createRoomDirectionTitle;

  /// No description provided for @createRoomDirectionEsToEn.
  ///
  /// In en, this message translates to:
  /// **'ES → EN'**
  String get createRoomDirectionEsToEn;

  /// No description provided for @createRoomDirectionEnToEs.
  ///
  /// In en, this message translates to:
  /// **'EN → ES'**
  String get createRoomDirectionEnToEs;

  /// No description provided for @createRoomCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get createRoomCategoryTitle;

  /// No description provided for @createRoomLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'LOADING CATEGORIES…'**
  String get createRoomLoadingCategories;

  /// No description provided for @createRoomCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get createRoomCategoryAll;

  /// No description provided for @createRoomVisibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get createRoomVisibilityTitle;

  /// No description provided for @createRoomVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get createRoomVisibilityPrivate;

  /// No description provided for @createRoomVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get createRoomVisibilityPublic;

  /// No description provided for @createRoomVisibilityPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'PRIVATE ROOMS CAN ONLY BE OPENED WITH THE 4-CHARACTER CODE'**
  String get createRoomVisibilityPrivateHint;

  /// No description provided for @createRoomSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get createRoomSaving;

  /// No description provided for @createRoomCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating room…'**
  String get createRoomCreating;

  /// No description provided for @createRoomSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get createRoomSaveChanges;

  /// No description provided for @joinRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a room'**
  String get joinRoomTitle;

  /// No description provided for @joinRoomModeSprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Sprint'**
  String get joinRoomModeSprintTitle;

  /// No description provided for @joinRoomModeDuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation duel'**
  String get joinRoomModeDuelTitle;

  /// No description provided for @joinRoomModeSprintDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete as many words as possible in a minute.'**
  String get joinRoomModeSprintDescription;

  /// No description provided for @joinRoomModeDuelDescription.
  ///
  /// In en, this message translates to:
  /// **'Look at the word and type its translation into the opposite language.'**
  String get joinRoomModeDuelDescription;

  /// No description provided for @joinRoomCodeInputHint.
  ///
  /// In en, this message translates to:
  /// **'XXXX'**
  String get joinRoomCodeInputHint;

  /// No description provided for @joinRoomJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get joinRoomJoining;

  /// No description provided for @joinRoomJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinRoomJoin;

  /// No description provided for @joinRoomCodeHint.
  ///
  /// In en, this message translates to:
  /// **'ASK YOUR RIVAL FOR THE 4-CHARACTER CODE OR JOIN A PUBLIC ROOM.'**
  String get joinRoomCodeHint;

  /// No description provided for @joinRoomNeedCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-character code'**
  String get joinRoomNeedCode;

  /// No description provided for @joinRoomPublicRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'PUBLIC ROOMS'**
  String get joinRoomPublicRoomsTitle;

  /// No description provided for @joinRoomModeDuelTag.
  ///
  /// In en, this message translates to:
  /// **'DUEL'**
  String get joinRoomModeDuelTag;

  /// No description provided for @joinRoomModeSprintTag.
  ///
  /// In en, this message translates to:
  /// **'SPRINT'**
  String get joinRoomModeSprintTag;

  /// No description provided for @joinRoomPublicRoomsError.
  ///
  /// In en, this message translates to:
  /// **'COULD NOT LOAD THE PUBLIC ROOMS'**
  String get joinRoomPublicRoomsError;

  /// No description provided for @joinRoomRoomMetaLine.
  ///
  /// In en, this message translates to:
  /// **'{seconds}S · {mode}'**
  String joinRoomRoomMetaLine(Object mode, Object seconds);

  /// No description provided for @joinRoomEmptyPublicRooms.
  ///
  /// In en, this message translates to:
  /// **'NO PUBLIC ROOMS RIGHT NOW'**
  String get joinRoomEmptyPublicRooms;

  /// No description provided for @joinRoomEmptyPublicRoomsHint.
  ///
  /// In en, this message translates to:
  /// **'CREATE A ROOM OR SHARE YOUR CODE WITH A RIVAL.'**
  String get joinRoomEmptyPublicRoomsHint;

  /// No description provided for @practiceConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice setup'**
  String get practiceConfigTitle;

  /// No description provided for @practiceConfigModeSprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Sprint'**
  String get practiceConfigModeSprintTitle;

  /// No description provided for @practiceConfigModeDuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation duel'**
  String get practiceConfigModeDuelTitle;

  /// No description provided for @practiceConfigModeSprintDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice words only, no rival.'**
  String get practiceConfigModeSprintDescription;

  /// No description provided for @practiceConfigModeDuelDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice translations only, no rival.'**
  String get practiceConfigModeDuelDescription;

  /// No description provided for @practiceConfigTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Match time'**
  String get practiceConfigTimerTitle;

  /// No description provided for @practiceConfigDirectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation direction'**
  String get practiceConfigDirectionTitle;

  /// No description provided for @practiceConfigDirectionEsToEn.
  ///
  /// In en, this message translates to:
  /// **'ES → EN'**
  String get practiceConfigDirectionEsToEn;

  /// No description provided for @practiceConfigDirectionEnToEs.
  ///
  /// In en, this message translates to:
  /// **'EN → ES'**
  String get practiceConfigDirectionEnToEs;

  /// No description provided for @practiceConfigCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get practiceConfigCategoryTitle;

  /// No description provided for @practiceConfigLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'LOADING CATEGORIES…'**
  String get practiceConfigLoadingCategories;

  /// No description provided for @practiceConfigCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get practiceConfigCategoryAll;

  /// No description provided for @practiceConfigStart.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get practiceConfigStart;

  /// No description provided for @practiceResultScoreHitsLabel.
  ///
  /// In en, this message translates to:
  /// **'HITS'**
  String get practiceResultScoreHitsLabel;

  /// No description provided for @practiceResultScoreWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'WORDS'**
  String get practiceResultScoreWordsLabel;

  /// No description provided for @practiceResultGoodPractice.
  ///
  /// In en, this message translates to:
  /// **'GREAT PRACTICE!'**
  String get practiceResultGoodPractice;

  /// No description provided for @practiceResultWpmLabel.
  ///
  /// In en, this message translates to:
  /// **'WPM'**
  String get practiceResultWpmLabel;

  /// No description provided for @practiceResultAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'ACCURACY'**
  String get practiceResultAccuracyLabel;

  /// No description provided for @practiceResultPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get practiceResultPlayAgain;

  /// No description provided for @practiceResultBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get practiceResultBackToMenu;

  /// No description provided for @sprintScreenClassification.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get sprintScreenClassification;

  /// No description provided for @sprintScreenTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s Left'**
  String sprintScreenTimeLeft(Object seconds);

  /// No description provided for @sprintScreenRivalProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String sprintScreenRivalProgress(Object percent);

  /// No description provided for @sprintScreenReopenKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sprintScreenReopenKeyboard;

  /// No description provided for @liveOpponentRowPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String liveOpponentRowPercent(Object percent);

  /// No description provided for @dangerZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'DANGER ZONE'**
  String get dangerZoneLabel;

  /// No description provided for @sprintResultWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get sprintResultWordsLabel;

  /// No description provided for @sprintResultHitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Hits'**
  String get sprintResultHitsLabel;

  /// No description provided for @sprintResultWpmLabel.
  ///
  /// In en, this message translates to:
  /// **'WPM'**
  String get sprintResultWpmLabel;

  /// No description provided for @sprintResultPrecisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get sprintResultPrecisionLabel;

  /// No description provided for @sprintResultVictoryTitle.
  ///
  /// In en, this message translates to:
  /// **'VICTORY!'**
  String get sprintResultVictoryTitle;

  /// No description provided for @sprintResultDefeatTitle.
  ///
  /// In en, this message translates to:
  /// **'DEFEAT'**
  String get sprintResultDefeatTitle;

  /// No description provided for @sprintResultDrawTitle.
  ///
  /// In en, this message translates to:
  /// **'DRAW!'**
  String get sprintResultDrawTitle;

  /// No description provided for @sprintResultWonSummary.
  ///
  /// In en, this message translates to:
  /// **'You destroyed the keyboard'**
  String get sprintResultWonSummary;

  /// No description provided for @sprintResultLostSummary.
  ///
  /// In en, this message translates to:
  /// **'Not your day, this time was for'**
  String get sprintResultLostSummary;

  /// No description provided for @sprintResultDrawSummary.
  ///
  /// In en, this message translates to:
  /// **'Dead even against'**
  String get sprintResultDrawSummary;

  /// No description provided for @sprintResultBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get sprintResultBackToMenu;

  /// No description provided for @resultPodiumRowPoints.
  ///
  /// In en, this message translates to:
  /// **'PTS'**
  String get resultPodiumRowPoints;

  /// No description provided for @duelWaitingPlayers.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR PLAYERS TO FINISH'**
  String get duelWaitingPlayers;

  /// No description provided for @duelTitle.
  ///
  /// In en, this message translates to:
  /// **'DUEL'**
  String get duelTitle;

  /// No description provided for @duelTimer.
  ///
  /// In en, this message translates to:
  /// **'00:{timeLeft}'**
  String duelTimer(Object timeLeft);

  /// No description provided for @duelRound.
  ///
  /// In en, this message translates to:
  /// **'ROUND {current}/{total}'**
  String duelRound(Object current, Object total);

  /// No description provided for @duelNoWords.
  ///
  /// In en, this message translates to:
  /// **'NO WORDS'**
  String get duelNoWords;

  /// No description provided for @duelInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type the translation…'**
  String get duelInputHint;

  /// No description provided for @duelSkipCount.
  ///
  /// In en, this message translates to:
  /// **'Change word ({skips})'**
  String duelSkipCount(Object skips);

  /// No description provided for @duelDontKnow.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know it · change'**
  String get duelDontKnow;

  /// No description provided for @duelOppRowPoints.
  ///
  /// In en, this message translates to:
  /// **'{score} pts'**
  String duelOppRowPoints(Object score);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFILE MANAGER'**
  String get profileTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'General settings'**
  String get settingsTitle;

  /// No description provided for @settingsNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get settingsNameUpdated;

  /// No description provided for @settingsError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String settingsError(Object error);

  /// No description provided for @settingsDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get settingsDisplayName;

  /// No description provided for @settingsSaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get settingsSaveName;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsSoundEffectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable the app\'s sounds.'**
  String get settingsSoundEffectsSubtitle;

  /// No description provided for @settingsSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get settingsSession;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your cloud profile and local data will be deleted. This cannot be undone. Continue?'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsDeleteNeedsLogin.
  ///
  /// In en, this message translates to:
  /// **'For security, sign in again and try once more.'**
  String get settingsDeleteNeedsLogin;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get settingsLanguageSpanish;

  /// No description provided for @settingsLanguageSerbian.
  ///
  /// In en, this message translates to:
  /// **'Serbian'**
  String get settingsLanguageSerbian;

  /// No description provided for @settingsLocalDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Profile preferences like language or sounds is stored locally on this device.'**
  String get settingsLocalDataNotice;

  /// No description provided for @profileError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String profileError(Object error);

  /// No description provided for @profileGuestAccount.
  ///
  /// In en, this message translates to:
  /// **'GUEST ACCOUNT'**
  String get profileGuestAccount;

  /// No description provided for @profileConnectedAccount.
  ///
  /// In en, this message translates to:
  /// **'CONNECTED ACCOUNT'**
  String get profileConnectedAccount;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, sound and session'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileChangeIcon.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get profileChangeIcon;

  /// No description provided for @profileChooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose your avatar'**
  String get profileChooseAvatar;

  /// No description provided for @profileGlobalStatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WPM, accuracy and wins'**
  String get profileGlobalStatsSubtitle;

  /// No description provided for @profileFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get profileFeedback;

  /// No description provided for @profileFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send us your opinion'**
  String get profileFeedbackSubtitle;

  /// No description provided for @profileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get profileDefaultName;

  /// No description provided for @avatarPickerError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String avatarPickerError(Object error);

  /// No description provided for @avatarPickerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Icon updated'**
  String get avatarPickerUpdated;

  /// No description provided for @avatarLocked.
  ///
  /// In en, this message translates to:
  /// **'🔒 {price}'**
  String avatarLocked(Object price);

  /// No description provided for @avatarBuyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy avatar'**
  String get avatarBuyConfirmTitle;

  /// No description provided for @avatarBuyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This avatar costs {price} coins. You have {coins}. Do you want to buy it?'**
  String avatarBuyConfirmBody(Object coins, Object price);

  /// No description provided for @avatarPurchaseInsufficientCoins.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough coins. Watch an ad to earn more.'**
  String get avatarPurchaseInsufficientCoins;

  /// No description provided for @avatarPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Avatar unlocked!'**
  String get avatarPurchaseSuccess;

  /// No description provided for @avatarPurchaseError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t buy the avatar. Try again.'**
  String get avatarPurchaseError;

  /// No description provided for @lanConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get lanConnectionLost;

  /// No description provided for @watchAdForCoins.
  ///
  /// In en, this message translates to:
  /// **'Watch ad: +{coins} coins'**
  String watchAdForCoins(Object coins);

  /// No description provided for @watchAdRewardEarned.
  ///
  /// In en, this message translates to:
  /// **'You earned {coins} coins!'**
  String watchAdRewardEarned(Object coins);

  /// No description provided for @watchAdNotReady.
  ///
  /// In en, this message translates to:
  /// **'No ad available right now. Try again in a few seconds.'**
  String get watchAdNotReady;

  /// No description provided for @avatarCategoryRobots.
  ///
  /// In en, this message translates to:
  /// **'Robots'**
  String get avatarCategoryRobots;

  /// No description provided for @avatarCategoryCriaturas.
  ///
  /// In en, this message translates to:
  /// **'Critters'**
  String get avatarCategoryCriaturas;

  /// No description provided for @avatarCategoryPixel.
  ///
  /// In en, this message translates to:
  /// **'Pixel'**
  String get avatarCategoryPixel;

  /// No description provided for @avatarCategoryEmojis.
  ///
  /// In en, this message translates to:
  /// **'Emojis'**
  String get avatarCategoryEmojis;

  /// No description provided for @globalStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Global statistics'**
  String get globalStatsTitle;

  /// No description provided for @globalStatsError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String globalStatsError(Object error);

  /// No description provided for @globalStatsTotalGames.
  ///
  /// In en, this message translates to:
  /// **'Total games'**
  String get globalStatsTotalGames;

  /// No description provided for @globalStatsWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get globalStatsWins;

  /// No description provided for @globalStatsAverageWpm.
  ///
  /// In en, this message translates to:
  /// **'Average WPM'**
  String get globalStatsAverageWpm;

  /// No description provided for @globalStatsBestWpm.
  ///
  /// In en, this message translates to:
  /// **'Best WPM'**
  String get globalStatsBestWpm;

  /// No description provided for @globalStatsAverageAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Average accuracy'**
  String get globalStatsAverageAccuracy;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'HISTORY'**
  String get historyTitle;

  /// No description provided for @historyError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String historyError(Object error);

  /// No description provided for @historyInfoHelper.
  ///
  /// In en, this message translates to:
  /// **'Data associated with the games history is stored locally on this device.'**
  String get historyInfoHelper;

  /// No description provided for @matchCardSprintMode.
  ///
  /// In en, this message translates to:
  /// **'Sprint 60s'**
  String get matchCardSprintMode;

  /// No description provided for @matchCardDuelMode.
  ///
  /// In en, this message translates to:
  /// **'Duel'**
  String get matchCardDuelMode;

  /// No description provided for @matchCardDate.
  ///
  /// In en, this message translates to:
  /// **'{day}/{month}/{year} · {hour}:{minute}'**
  String matchCardDate(
    Object day,
    Object hour,
    Object minute,
    Object month,
    Object year,
  );

  /// No description provided for @matchCardStatWords.
  ///
  /// In en, this message translates to:
  /// **'WORDS'**
  String get matchCardStatWords;

  /// No description provided for @matchCardStatWpm.
  ///
  /// In en, this message translates to:
  /// **'WPM'**
  String get matchCardStatWpm;

  /// No description provided for @matchCardStatAcc.
  ///
  /// In en, this message translates to:
  /// **'ACC'**
  String get matchCardStatAcc;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'NO MATCHES YET'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'YOUR MATCHES WILL SHOW UP HERE WHEN YOU FINISH ONE.'**
  String get emptyHistorySubtitle;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackTitleSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackTitleSending;

  /// No description provided for @feedbackHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'REPORT A PROBLEM'**
  String get feedbackHeaderTitle;

  /// No description provided for @feedbackHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'TELL US WHAT HAPPENED AND WE\'LL REVIEW IT'**
  String get feedbackHeaderSubtitle;

  /// No description provided for @feedbackTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'TYPE'**
  String get feedbackTypeLabel;

  /// No description provided for @feedbackProblemLabel.
  ///
  /// In en, this message translates to:
  /// **'THE PROBLEM'**
  String get feedbackProblemLabel;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem…'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by: {userName}'**
  String feedbackReportedBy(Object userName);

  /// No description provided for @feedbackFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get feedbackFallbackName;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Feedback sent. Thanks!'**
  String get feedbackSent;

  /// No description provided for @feedbackErrorSubmit.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send feedback. Please try again.'**
  String get feedbackErrorSubmit;

  /// No description provided for @feedbackCategoryBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackCategoryBug;

  /// No description provided for @feedbackCategoryIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackCategoryIdea;

  /// No description provided for @feedbackCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackCategoryOther;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'TYPE FAST'**
  String get splashTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'TYPE. COMPETE. WIN.'**
  String get splashTagline;

  /// No description provided for @splashStepFirebase.
  ///
  /// In en, this message translates to:
  /// **'Firebase'**
  String get splashStepFirebase;

  /// No description provided for @splashStepHive.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get splashStepHive;

  /// No description provided for @splashStepAds.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get splashStepAds;

  /// No description provided for @splashStepAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get splashStepAudio;

  /// No description provided for @splashStepSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get splashStepSession;

  /// No description provided for @shellTabHome.
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get shellTabHome;

  /// No description provided for @shellTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get shellTabHistory;

  /// No description provided for @shellTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get shellTabProfile;

  /// No description provided for @matchmakingHomeModeBastaTitle.
  ///
  /// In en, this message translates to:
  /// **'Basta'**
  String get matchmakingHomeModeBastaTitle;

  /// No description provided for @matchmakingHomeModeBastaDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete each category before time runs out.'**
  String get matchmakingHomeModeBastaDescription;

  /// No description provided for @roomEntryModeBastaTitle.
  ///
  /// In en, this message translates to:
  /// **'Basta'**
  String get roomEntryModeBastaTitle;

  /// No description provided for @roomEntryModeBastaDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete each category before the clock runs out.'**
  String get roomEntryModeBastaDescription;

  /// No description provided for @practiceConfigModeBastaTitle.
  ///
  /// In en, this message translates to:
  /// **'Basta'**
  String get practiceConfigModeBastaTitle;

  /// No description provided for @practiceConfigModeBastaDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice writing words for each category, no rival.'**
  String get practiceConfigModeBastaDescription;

  /// No description provided for @practiceConfigCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get practiceConfigCategoriesTitle;

  /// No description provided for @practiceConfigCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get practiceConfigCategoryHint;

  /// No description provided for @practiceConfigEmptyCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Add at least one category'**
  String get practiceConfigEmptyCategoriesHint;

  /// No description provided for @bastaDefaultCategoryAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get bastaDefaultCategoryAnimal;

  /// No description provided for @bastaDefaultCategoryCityOrCountry.
  ///
  /// In en, this message translates to:
  /// **'City or country'**
  String get bastaDefaultCategoryCityOrCountry;

  /// No description provided for @bastaDefaultCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get bastaDefaultCategoryFood;

  /// No description provided for @bastaDefaultCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get bastaDefaultCategoryName;

  /// No description provided for @createRoomRoundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get createRoomRoundsTitle;

  /// No description provided for @createRoomCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get createRoomCategoriesTitle;

  /// No description provided for @createRoomCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get createRoomCategoryHint;

  /// No description provided for @createRoomEmptyCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Add at least one category'**
  String get createRoomEmptyCategoriesHint;

  /// No description provided for @lobbySettingRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get lobbySettingRounds;

  /// No description provided for @lobbySettingCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get lobbySettingCategories;

  /// No description provided for @bastaLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'Round letter'**
  String get bastaLetterTitle;

  /// No description provided for @bastaLetterLabel.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get bastaLetterLabel;

  /// No description provided for @bastaLetterSpinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Spin the wheel to pick the letter for everyone'**
  String get bastaLetterSpinPrompt;

  /// No description provided for @bastaLetterSpin.
  ///
  /// In en, this message translates to:
  /// **'Spin'**
  String get bastaLetterSpin;

  /// No description provided for @bastaLetterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the spin…'**
  String get bastaLetterWaiting;

  /// No description provided for @bastaRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Round {current}/{total}'**
  String bastaRoundLabel(int current, int total);

  /// No description provided for @bastaGameStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get bastaGameStop;

  /// No description provided for @bastaGameStopHint.
  ///
  /// In en, this message translates to:
  /// **'Ends the round for everyone'**
  String get bastaGameStopHint;

  /// No description provided for @bastaGameStopIncompleteHint.
  ///
  /// In en, this message translates to:
  /// **'Complete every category to stop'**
  String get bastaGameStopIncompleteHint;

  /// No description provided for @bastaGameTimer.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bastaGameTimer;

  /// No description provided for @bastaGameFilledCount.
  ///
  /// In en, this message translates to:
  /// **'{filled}/{total} answered'**
  String bastaGameFilledCount(Object filled, Object total);

  /// No description provided for @bastaGameNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories this round'**
  String get bastaGameNoCategories;

  /// No description provided for @bastaGameInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type…'**
  String get bastaGameInputHint;

  /// No description provided for @bastaCorrectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get bastaCorrectionTitle;

  /// No description provided for @bastaCorrectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Veto invalid words'**
  String get bastaCorrectionSubtitle;

  /// No description provided for @bastaCorrectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get bastaCorrectionRejected;

  /// No description provided for @bastaCorrectionFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish correction'**
  String get bastaCorrectionFinish;

  /// No description provided for @bastaYouLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get bastaYouLabel;

  /// No description provided for @bastaResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get bastaResultTitle;

  /// No description provided for @bastaResultDrawLabel.
  ///
  /// In en, this message translates to:
  /// **'It\'s a draw!'**
  String get bastaResultDrawLabel;

  /// No description provided for @bastaResultNextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get bastaResultNextRound;

  /// No description provided for @bastaResultMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get bastaResultMarkReady;

  /// No description provided for @bastaResultReadyDone.
  ///
  /// In en, this message translates to:
  /// **'Ready!'**
  String get bastaResultReadyDone;

  /// No description provided for @bastaResultWaitingOthers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other players ({done}/{total})'**
  String bastaResultWaitingOthers(int done, int total);

  /// No description provided for @bastaResultWaitingHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host…'**
  String get bastaResultWaitingHost;

  /// No description provided for @bastaResultBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get bastaResultBackHome;

  /// No description provided for @bastaScorePoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String bastaScorePoints(Object points);

  /// No description provided for @bastaScoreTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get bastaScoreTotal;

  /// No description provided for @bastaScoreRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get bastaScoreRound;

  /// No description provided for @roomEntryHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get roomEntryHelpTooltip;

  /// No description provided for @gameRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get gameRulesTitle;

  /// No description provided for @gameRulesObjectiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get gameRulesObjectiveTitle;

  /// No description provided for @gameRulesHowToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get gameRulesHowToTitle;

  /// No description provided for @gameRulesRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get gameRulesRulesTitle;

  /// No description provided for @gameRulesScoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Scoring'**
  String get gameRulesScoringTitle;

  /// No description provided for @gameRulesObjectiveSprint.
  ///
  /// In en, this message translates to:
  /// **'Type as many words as you can before time runs out.'**
  String get gameRulesObjectiveSprint;

  /// No description provided for @gameRulesHowToSprint.
  ///
  /// In en, this message translates to:
  /// **'• Words fall from the top.\n• Type to lock the active word.\n• Complete the exact word to score 1 point.\n• A mistake trims back to the valid prefix.'**
  String get gameRulesHowToSprint;

  /// No description provided for @gameRulesRulesSprint.
  ///
  /// In en, this message translates to:
  /// **'• Configurable time: 30, 60, 90, 120 s (180 s on LAN).\n• Everyone plays the same word list.\n• Highest score when time ends wins.'**
  String get gameRulesRulesSprint;

  /// No description provided for @gameRulesScoringSprint.
  ///
  /// In en, this message translates to:
  /// **'• 1 point per completed word.\n• WPM = (chars / 5) / minutes.\n• Accuracy = (chars - errors) / chars.'**
  String get gameRulesScoringSprint;

  /// No description provided for @gameRulesObjectiveDuel.
  ///
  /// In en, this message translates to:
  /// **'Translate more words than your rival before time runs out.'**
  String get gameRulesObjectiveDuel;

  /// No description provided for @gameRulesHowToDuel.
  ///
  /// In en, this message translates to:
  /// **'• Look at the word and type its translation.\n• Press Enter to confirm and move on.\n• Use change to skip one you don\'t know.\n• Configurable direction: ES → EN or EN → ES.'**
  String get gameRulesHowToDuel;

  /// No description provided for @gameRulesRulesDuel.
  ///
  /// In en, this message translates to:
  /// **'• Same word set for everyone (24 online, 20 on LAN).\n• Configurable duration: 30, 60, 90, 120 s.\n• Checks ignore case, spaces and punctuation.'**
  String get gameRulesRulesDuel;

  /// No description provided for @gameRulesScoringDuel.
  ///
  /// In en, this message translates to:
  /// **'• 1 point per hit.\n• Tie: fewest skips wins.\n• Then: highest WPM wins.'**
  String get gameRulesScoringDuel;

  /// No description provided for @gameRulesObjectiveBasta.
  ///
  /// In en, this message translates to:
  /// **'Score the most points after N rounds by writing one word per category with the drawn letter.'**
  String get gameRulesObjectiveBasta;

  /// No description provided for @gameRulesHowToBasta.
  ///
  /// In en, this message translates to:
  /// **'• The wheel picks one letter for everyone.\n• Write one word per category starting with it.\n• Fill everything and hit STOP to close the round.\n• Veto invalid words in correction.'**
  String get gameRulesHowToBasta;

  /// No description provided for @gameRulesRulesBasta.
  ///
  /// In en, this message translates to:
  /// **'• STOP only works when everything is filled.\n• 60 s per round, 5 rounds by default (1 in practice).\n• Empty is 0 and majority veto voids the word.'**
  String get gameRulesRulesBasta;

  /// No description provided for @gameRulesScoringBasta.
  ///
  /// In en, this message translates to:
  /// **'• Unique valid word: 10 pts.\n• Repeated word: 5 pts each.\n• Invalid, vetoed or empty: 0 pts.'**
  String get gameRulesScoringBasta;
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
      <String>['en', 'es', 'sr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'sr':
      return AppLocalizationsSr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
