import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ja'),
    Locale('vi'),
    Locale('zh')
  ];

  /// No description provided for @tabAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get tabAi;

  /// No description provided for @tabChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get tabChats;

  /// No description provided for @tabCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get tabCalls;

  /// No description provided for @tabAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get tabAlerts;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @activeSession.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE SESSION'**
  String get activeSession;

  /// No description provided for @searchConversations.
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get searchConversations;

  /// No description provided for @messageInputHint.
  ///
  /// In en, this message translates to:
  /// **'Message Neural AI...'**
  String get messageInputHint;

  /// No description provided for @projectGoals.
  ///
  /// In en, this message translates to:
  /// **'Project goals: Optimize latency by 100ms & guarantee offline cache'**
  String get projectGoals;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileSettings;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @aiEngineSettings.
  ///
  /// In en, this message translates to:
  /// **'AI ENGINE SETTINGS'**
  String get aiEngineSettings;

  /// No description provided for @activeAiEngine.
  ///
  /// In en, this message translates to:
  /// **'Active AI Engine'**
  String get activeAiEngine;

  /// No description provided for @googleGeminiLive.
  ///
  /// In en, this message translates to:
  /// **'Google Gemini'**
  String get googleGeminiLive;

  /// No description provided for @localLlmOllama.
  ///
  /// In en, this message translates to:
  /// **'Local LLM (Ollama)'**
  String get localLlmOllama;

  /// No description provided for @neuralAiMock.
  ///
  /// In en, this message translates to:
  /// **'Neural AI (Mock)'**
  String get neuralAiMock;

  /// No description provided for @geminiApiKey.
  ///
  /// In en, this message translates to:
  /// **'Google AI Studio API Key'**
  String get geminiApiKey;

  /// No description provided for @pasteApiKey.
  ///
  /// In en, this message translates to:
  /// **'Paste AI Studio API Key'**
  String get pasteApiKey;

  /// No description provided for @localEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Local LLM Endpoint (Ollama / LM Studio)'**
  String get localEndpoint;

  /// No description provided for @storedNotice.
  ///
  /// In en, this message translates to:
  /// **'Stored securely in local SQLite database for future sessions'**
  String get storedNotice;

  /// No description provided for @ollamaRunningNotice.
  ///
  /// In en, this message translates to:
  /// **'Stored in local database. Make sure Ollama/LM Studio is running.'**
  String get ollamaRunningNotice;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get appearance;

  /// No description provided for @themeSelection.
  ///
  /// In en, this message translates to:
  /// **'Theme Selection'**
  String get themeSelection;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'GENERAL'**
  String get general;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'INFORMATION'**
  String get information;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About LotusConnect'**
  String get about;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @keySaved.
  ///
  /// In en, this message translates to:
  /// **'Gemini API Key saved to database!'**
  String get keySaved;

  /// No description provided for @noConfigRequired.
  ///
  /// In en, this message translates to:
  /// **'Mock mode does not require any endpoint configuration.'**
  String get noConfigRequired;

  /// No description provided for @voiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get voiceCall;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get videoCall;

  /// No description provided for @privateConversation.
  ///
  /// In en, this message translates to:
  /// **'Private conversation'**
  String get privateConversation;

  /// No description provided for @contactsAndFriends.
  ///
  /// In en, this message translates to:
  /// **'Contacts & Friends'**
  String get contactsAndFriends;

  /// No description provided for @startChatWithUserUuid.
  ///
  /// In en, this message translates to:
  /// **'Start Chat with User (UUID)'**
  String get startChatWithUserUuid;

  /// No description provided for @viewContactsAndFriends.
  ///
  /// In en, this message translates to:
  /// **'View Contacts & Friends'**
  String get viewContactsAndFriends;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add Friend'**
  String get addFriend;

  /// No description provided for @enterUsernameToSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Enter username of the user to send a friend request to:'**
  String get enterUsernameToSendRequest;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @refreshContacts.
  ///
  /// In en, this message translates to:
  /// **'Refresh Contacts'**
  String get refreshContacts;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get viewMore;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @friendRequests.
  ///
  /// In en, this message translates to:
  /// **'Friend Requests'**
  String get friendRequests;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete Message'**
  String get deleteMessage;

  /// No description provided for @deleteMessageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this message?'**
  String get deleteMessageConfirm;

  /// No description provided for @editMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit Message'**
  String get editMessage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @pleaseEnterRecipientPeerId.
  ///
  /// In en, this message translates to:
  /// **'Please enter a recipient Peer ID'**
  String get pleaseEnterRecipientPeerId;

  /// No description provided for @signalingEventLogs.
  ///
  /// In en, this message translates to:
  /// **'Signaling Event Logs'**
  String get signalingEventLogs;

  /// No description provided for @noEventsLoggedYet.
  ///
  /// In en, this message translates to:
  /// **'No events logged yet. Start a call to trace signaling traffic.'**
  String get noEventsLoggedYet;

  /// No description provided for @clearLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear Logs'**
  String get clearLogs;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @startNewCall.
  ///
  /// In en, this message translates to:
  /// **'Start New Call'**
  String get startNewCall;

  /// No description provided for @enterUserAddressToPlaceCall.
  ///
  /// In en, this message translates to:
  /// **'Enter user address/UUID to place a WebRTC call:'**
  String get enterUserAddressToPlaceCall;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @viewSignalingLogs.
  ///
  /// In en, this message translates to:
  /// **'View signaling logs'**
  String get viewSignalingLogs;

  /// No description provided for @refreshHistory.
  ///
  /// In en, this message translates to:
  /// **'Refresh history'**
  String get refreshHistory;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @searchFriendsOrCalls.
  ///
  /// In en, this message translates to:
  /// **'Search friends or calls...'**
  String get searchFriendsOrCalls;

  /// No description provided for @noFriendsFound.
  ///
  /// In en, this message translates to:
  /// **'No friends found'**
  String get noFriendsFound;

  /// No description provided for @noCallHistoryLogs.
  ///
  /// In en, this message translates to:
  /// **'No call history logs'**
  String get noCallHistoryLogs;

  /// No description provided for @incomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming Call'**
  String get incomingCall;

  /// No description provided for @outgoingCall.
  ///
  /// In en, this message translates to:
  /// **'Outgoing Call'**
  String get outgoingCall;

  /// No description provided for @calling.
  ///
  /// In en, this message translates to:
  /// **'Calling...'**
  String get calling;

  /// No description provided for @ringing.
  ///
  /// In en, this message translates to:
  /// **'Ringing...'**
  String get ringing;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @callEnded.
  ///
  /// In en, this message translates to:
  /// **'Call Ended'**
  String get callEnded;

  /// No description provided for @missedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed Call'**
  String get missedCall;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @videoOn.
  ///
  /// In en, this message translates to:
  /// **'Video On'**
  String get videoOn;

  /// No description provided for @videoOff.
  ///
  /// In en, this message translates to:
  /// **'Video Off'**
  String get videoOff;

  /// No description provided for @endCall.
  ///
  /// In en, this message translates to:
  /// **'End Call'**
  String get endCall;

  /// No description provided for @screenSharingSimulation.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing simulation initiated'**
  String get screenSharingSimulation;

  /// No description provided for @chatScreenOverlayOpened.
  ///
  /// In en, this message translates to:
  /// **'Chat screen overlay opened'**
  String get chatScreenOverlayOpened;

  /// No description provided for @moreWithOptionsOpened.
  ///
  /// In en, this message translates to:
  /// **'More call options opened'**
  String get moreWithOptionsOpened;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterday;

  /// No description provided for @older.
  ///
  /// In en, this message translates to:
  /// **'OLDER'**
  String get older;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind Me'**
  String get remindMe;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @voiceConnected.
  ///
  /// In en, this message translates to:
  /// **'Voice Connected'**
  String get voiceConnected;

  /// No description provided for @endToEndEncrypted.
  ///
  /// In en, this message translates to:
  /// **'END-TO-END ENCRYPTED'**
  String get endToEndEncrypted;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get you;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your secure conversations.'**
  String get signInSubtitle;

  /// No description provided for @joinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the future of secure communication.'**
  String get joinSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'FULL NAME'**
  String get fullNameLabel;

  /// No description provided for @enterFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name required'**
  String get fullNameRequired;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'USERNAME'**
  String get usernameLabel;

  /// No description provided for @chooseUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a unique username'**
  String get chooseUsernameHint;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username required'**
  String get usernameRequired;

  /// No description provided for @usernameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters'**
  String get usernameMinLength;

  /// No description provided for @usernameAlphanumericOnly.
  ///
  /// In en, this message translates to:
  /// **'Only alphanumeric characters & underscores'**
  String get usernameAlphanumericOnly;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'EMAIL ADDRESS'**
  String get emailAddressLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@company.com'**
  String get emailHint;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get passwordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'•••••••••'**
  String get loginPasswordHint;

  /// No description provided for @createPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a strong password'**
  String get createPasswordHint;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM PASSWORD'**
  String get confirmPasswordLabel;

  /// No description provided for @repeatPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get repeatPasswordHint;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password required'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @agreeToTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeToTermsPrefix;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andWord;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @mustAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'You must agree to the Terms of Service & Privacy Policy.'**
  String get mustAgreeTerms;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @logInButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logInButton;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountButton;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'OR CONTINUE WITH'**
  String get orContinueWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @registerAction.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerAction;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Please login.'**
  String get registrationSuccess;

  /// No description provided for @authenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get authenticationFailed;

  /// No description provided for @configureServerHost.
  ///
  /// In en, this message translates to:
  /// **'Configure Server Host'**
  String get configureServerHost;

  /// No description provided for @enterBackendBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter the backend base URL (e.g. http://10.0.2.2:8080/api/v1):'**
  String get enterBackendBaseUrl;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @egUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. johndoe'**
  String get egUsernameHint;

  /// Notification when a friend request is sent
  ///
  /// In en, this message translates to:
  /// **'Friend request sent to @{username}'**
  String friendRequestSentTo(String username);

  /// No description provided for @failedToSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to send request'**
  String get failedToSendRequest;

  /// No description provided for @searchFriends.
  ///
  /// In en, this message translates to:
  /// **'Search friends...'**
  String get searchFriends;

  /// No description provided for @myFriends.
  ///
  /// In en, this message translates to:
  /// **'MY FRIENDS'**
  String get myFriends;

  /// No description provided for @allFriends.
  ///
  /// In en, this message translates to:
  /// **'ALL FRIENDS'**
  String get allFriends;

  /// No description provided for @globalSearchAddFriends.
  ///
  /// In en, this message translates to:
  /// **'GLOBAL SEARCH / ADD FRIENDS'**
  String get globalSearchAddFriends;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @friendRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Friend request accepted!'**
  String get friendRequestAccepted;

  /// No description provided for @failedToAcceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept request'**
  String get failedToAcceptRequest;

  /// No description provided for @friendRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Friend request rejected!'**
  String get friendRequestRejected;

  /// No description provided for @failedToRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject request'**
  String get failedToRejectRequest;

  /// No description provided for @noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'No Contacts found'**
  String get noContactsFound;

  /// No description provided for @noMatchingResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results for your query.'**
  String get noMatchingResults;

  /// No description provided for @sendFriendRequestsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Send friend requests to start chatting and calling.'**
  String get sendFriendRequestsPrompt;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noPendingRequests;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get unknownUser;

  /// No description provided for @unfriend.
  ///
  /// In en, this message translates to:
  /// **'Unfriend'**
  String get unfriend;

  /// Confirmation message before removing a friend
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {name}?'**
  String unfriendConfirmation(String name);

  /// No description provided for @friendRemoved.
  ///
  /// In en, this message translates to:
  /// **'Friend removed successfully'**
  String get friendRemoved;

  /// No description provided for @failedToRemoveFriend.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove friend'**
  String get failedToRemoveFriend;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @topComments.
  ///
  /// In en, this message translates to:
  /// **'Top comments'**
  String get topComments;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get oldestFirst;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noCommentsYet;

  /// No description provided for @startConversationPrompt.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation and share what you think!'**
  String get startConversationPrompt;

  /// Hint in active live chat text input field
  ///
  /// In en, this message translates to:
  /// **'Say something nice...'**
  String get saySomethingNice;

  /// Placeholder on the comment input bar
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get addCommentHint;

  /// Hint text when replying to a user in comment bar
  ///
  /// In en, this message translates to:
  /// **'Reply to @{username}...'**
  String replyToUserHint(String username);

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to '**
  String get replyingTo;

  /// No description provided for @replyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyAction;

  /// No description provided for @likeAction.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get likeAction;

  /// No description provided for @loveAction.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get loveAction;

  /// No description provided for @hahaAction.
  ///
  /// In en, this message translates to:
  /// **'Haha'**
  String get hahaAction;

  /// No description provided for @fireAction.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get fireAction;

  /// No description provided for @wowAction.
  ///
  /// In en, this message translates to:
  /// **'Wow'**
  String get wowAction;

  /// No description provided for @sadAction.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get sadAction;

  /// No description provided for @editedTag.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get editedTag;

  /// No description provided for @authorBadge.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get authorBadge;

  /// No description provided for @pinnedBadge.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedBadge;

  /// No description provided for @pinnedByCreator.
  ///
  /// In en, this message translates to:
  /// **'Pinned by creator'**
  String get pinnedByCreator;

  /// No description provided for @pinComment.
  ///
  /// In en, this message translates to:
  /// **'Pin comment'**
  String get pinComment;

  /// No description provided for @unpinComment.
  ///
  /// In en, this message translates to:
  /// **'Unpin comment'**
  String get unpinComment;

  /// No description provided for @editComment.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editComment;

  /// No description provided for @editCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Edit your comment...'**
  String get editCommentHint;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @deleteCommentConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete comment?'**
  String get deleteCommentConfirmTitle;

  /// No description provided for @deleteCommentConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this comment? This cannot be undone.'**
  String get deleteCommentConfirmMessage;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @commentCopied.
  ///
  /// In en, this message translates to:
  /// **'Comment copied to clipboard'**
  String get commentCopied;

  /// No description provided for @reportComment.
  ///
  /// In en, this message translates to:
  /// **'Report comment'**
  String get reportComment;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get reportSubmitted;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @seeLess.
  ///
  /// In en, this message translates to:
  /// **'See less'**
  String get seeLess;

  /// No description provided for @viewOneReply.
  ///
  /// In en, this message translates to:
  /// **'View 1 reply'**
  String get viewOneReply;

  /// Button to expand multiple replies
  ///
  /// In en, this message translates to:
  /// **'View {count} replies'**
  String viewReplies(int count);

  /// No description provided for @viewMoreReplies.
  ///
  /// In en, this message translates to:
  /// **'View more replies...'**
  String get viewMoreReplies;

  /// No description provided for @hideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide replies'**
  String get hideReplies;

  /// Prompt on post card to view all comments
  ///
  /// In en, this message translates to:
  /// **'View all {count} comments'**
  String viewAllComments(int count);

  /// Title in reactions sheet
  ///
  /// In en, this message translates to:
  /// **'Reactions ({count})'**
  String reactionsCount(int count);

  /// All tab label in reactions sheet
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String allReactionsCount(int count);

  /// No description provided for @noReactionsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No reactions in this category'**
  String get noReactionsInCategory;

  /// Options menu action to reply to user
  ///
  /// In en, this message translates to:
  /// **'Reply to @{username}'**
  String replyToUserAction(String username);

  /// No description provided for @likeCountSingular.
  ///
  /// In en, this message translates to:
  /// **'1 like'**
  String get likeCountSingular;

  /// Plural likes label
  ///
  /// In en, this message translates to:
  /// **'{count} likes'**
  String likeCountPlural(int count);

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @liveStreams.
  ///
  /// In en, this message translates to:
  /// **'Live streams'**
  String get liveStreams;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create post'**
  String get createPost;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPostsYet;

  /// No description provided for @postDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post deleted successfully.'**
  String get postDeletedSuccess;

  /// No description provided for @postDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete post.'**
  String get postDeleteFailed;

  /// No description provided for @yourStory.
  ///
  /// In en, this message translates to:
  /// **'Your story'**
  String get yourStory;

  /// Hint text for feed create post bar
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind, {firstName}?'**
  String whatsOnYourMind(String firstName);

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @feeling.
  ///
  /// In en, this message translates to:
  /// **'Feeling'**
  String get feeling;

  /// No description provided for @beTheFirstToLike.
  ///
  /// In en, this message translates to:
  /// **'Be the first to like this'**
  String get beTheFirstToLike;

  /// No description provided for @likedBy.
  ///
  /// In en, this message translates to:
  /// **'Liked by '**
  String get likedBy;

  /// Label for other users who liked a post
  ///
  /// In en, this message translates to:
  /// **'{count} others'**
  String othersCount(String count);

  /// No description provided for @seeMoreInline.
  ///
  /// In en, this message translates to:
  /// **'...more'**
  String get seeMoreInline;

  /// No description provided for @postOptions.
  ///
  /// In en, this message translates to:
  /// **'Post Options'**
  String get postOptions;

  /// Count of media items in a post
  ///
  /// In en, this message translates to:
  /// **'{count} photos / videos'**
  String photosOrVideosCount(int count);

  /// No description provided for @editPost.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get editPost;

  /// Menu option to edit post audience
  ///
  /// In en, this message translates to:
  /// **'Edit audience ({visibility})'**
  String editAudience(String visibility);

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get deletePost;

  /// No description provided for @deletePostConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete post?'**
  String get deletePostConfirmTitle;

  /// No description provided for @deletePostConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this post? This cannot be undone.'**
  String get deletePostConfirmMessage;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @savePost.
  ///
  /// In en, this message translates to:
  /// **'Save post'**
  String get savePost;

  /// No description provided for @postSavedToCollection.
  ///
  /// In en, this message translates to:
  /// **'Post saved to collection'**
  String get postSavedToCollection;

  /// No description provided for @hidePost.
  ///
  /// In en, this message translates to:
  /// **'Hide post'**
  String get hidePost;

  /// No description provided for @postHiddenFromFeed.
  ///
  /// In en, this message translates to:
  /// **'Post hidden from feed'**
  String get postHiddenFromFeed;

  /// No description provided for @reportPost.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get reportPost;

  /// No description provided for @thankYouForReporting.
  ///
  /// In en, this message translates to:
  /// **'Thank you for reporting'**
  String get thankYouForReporting;

  /// No description provided for @copyLinkToPost.
  ///
  /// In en, this message translates to:
  /// **'Copy link to post'**
  String get copyLinkToPost;

  /// No description provided for @linkCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopiedToClipboard;

  /// No description provided for @visibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get visibilityPublic;

  /// No description provided for @visibilityFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get visibilityFriends;

  /// No description provided for @visibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get visibilityPrivate;

  /// Error message when image picking fails
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image: {error}'**
  String failedToPickImage(String error);

  /// Error message when picking a video fails
  ///
  /// In en, this message translates to:
  /// **'Failed to pick video: {error}'**
  String failedToPickVideo(String error);

  /// Snackbar notification when a photo filter is applied
  ///
  /// In en, this message translates to:
  /// **'Filter: {filterName}'**
  String filterApplied(String filterName);

  /// No description provided for @sharedToCloseFriends.
  ///
  /// In en, this message translates to:
  /// **'Shared to Close Friends! ⭐️'**
  String get sharedToCloseFriends;

  /// No description provided for @sharedToYourStory.
  ///
  /// In en, this message translates to:
  /// **'Shared to your story! ✨'**
  String get sharedToYourStory;

  /// No description provided for @failedToShareStory.
  ///
  /// In en, this message translates to:
  /// **'Failed to share story. Please try again.'**
  String get failedToShareStory;

  /// No description provided for @discardStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard story?'**
  String get discardStoryTitle;

  /// No description provided for @discardStoryMessage.
  ///
  /// In en, this message translates to:
  /// **'If you go back now, you\'ll lose any edits you made.'**
  String get discardStoryMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @textToolTooltip.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textToolTooltip;

  /// No description provided for @backgroundGradientTooltip.
  ///
  /// In en, this message translates to:
  /// **'Background gradient'**
  String get backgroundGradientTooltip;

  /// No description provided for @photoFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Photo filter'**
  String get photoFilterTooltip;

  /// No description provided for @stickersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickersTooltip;

  /// No description provided for @sharingStory.
  ///
  /// In en, this message translates to:
  /// **'Sharing story...'**
  String get sharingStory;

  /// No description provided for @tapToType.
  ///
  /// In en, this message translates to:
  /// **'Tap to type'**
  String get tapToType;

  /// No description provided for @modeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get modeCreate;

  /// No description provided for @modeGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get modeGallery;

  /// No description provided for @modeCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get modeCamera;

  /// No description provided for @pickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Pick Photo'**
  String get pickPhoto;

  /// No description provided for @pickVideo.
  ///
  /// In en, this message translates to:
  /// **'Pick Video'**
  String get pickVideo;

  /// No description provided for @closeFriends.
  ///
  /// In en, this message translates to:
  /// **'Close Friends'**
  String get closeFriends;

  /// No description provided for @storyAudience.
  ///
  /// In en, this message translates to:
  /// **'Story Audience'**
  String get storyAudience;

  /// No description provided for @storyAudiencePublicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anyone on Lotus Connect can view'**
  String get storyAudiencePublicSubtitle;

  /// No description provided for @storyAudienceCloseFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only people in your Close Friends list'**
  String get storyAudienceCloseFriendsSubtitle;

  /// No description provided for @storyAudienceFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visible only to accepted friends'**
  String get storyAudienceFriendsSubtitle;

  /// No description provided for @releaseToRemove.
  ///
  /// In en, this message translates to:
  /// **'Release to remove'**
  String get releaseToRemove;

  /// No description provided for @dragHereToDelete.
  ///
  /// In en, this message translates to:
  /// **'Drag here to delete'**
  String get dragHereToDelete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @typeSomething.
  ///
  /// In en, this message translates to:
  /// **'Type something...'**
  String get typeSomething;

  /// No description provided for @stickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickers;

  /// No description provided for @mentionSomeone.
  ///
  /// In en, this message translates to:
  /// **'Mention Someone'**
  String get mentionSomeone;

  /// No description provided for @mentionHint.
  ///
  /// In en, this message translates to:
  /// **'@username'**
  String get mentionHint;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @customLocation.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get customLocation;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add Location'**
  String get addLocation;

  /// No description provided for @cityOrVenueHint.
  ///
  /// In en, this message translates to:
  /// **'City or venue'**
  String get cityOrVenueHint;

  /// No description provided for @statusAndVibes.
  ///
  /// In en, this message translates to:
  /// **'Status & Vibes'**
  String get statusAndVibes;

  /// No description provided for @emojis.
  ///
  /// In en, this message translates to:
  /// **'Emojis'**
  String get emojis;

  /// No description provided for @discardPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard post?'**
  String get discardPostTitle;

  /// No description provided for @discardPostMessage.
  ///
  /// In en, this message translates to:
  /// **'If you go back now, your current post draft and attachments will be lost.'**
  String get discardPostMessage;

  /// Error message when picking images fails
  ///
  /// In en, this message translates to:
  /// **'Failed to pick images: {error}'**
  String failedToPickImages(String error);

  /// Error message when taking photo fails
  ///
  /// In en, this message translates to:
  /// **'Failed to capture photo: {error}'**
  String failedToCapturePhoto(String error);

  /// No description provided for @postUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post updated successfully!'**
  String get postUpdatedSuccess;

  /// No description provided for @postSharedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post shared successfully!'**
  String get postSharedSuccess;

  /// No description provided for @postAction.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postAction;

  /// No description provided for @isFeeling.
  ///
  /// In en, this message translates to:
  /// **'is feeling'**
  String get isFeeling;

  /// No description provided for @atLocation.
  ///
  /// In en, this message translates to:
  /// **'at'**
  String get atLocation;

  /// Number of media items selected in create post
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item selected} other{{count} items selected}}'**
  String itemsSelected(int count);

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get addMore;

  /// No description provided for @uploadingMediaAndPublishing.
  ///
  /// In en, this message translates to:
  /// **'Uploading media & publishing...'**
  String get uploadingMediaAndPublishing;

  /// No description provided for @savingChanges.
  ///
  /// In en, this message translates to:
  /// **'Saving changes...'**
  String get savingChanges;

  /// No description provided for @publishingPost.
  ///
  /// In en, this message translates to:
  /// **'Publishing post...'**
  String get publishingPost;

  /// No description provided for @addToYourPost.
  ///
  /// In en, this message translates to:
  /// **'Add to your post'**
  String get addToYourPost;

  /// No description provided for @photoVideoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Photo / Video'**
  String get photoVideoTooltip;

  /// No description provided for @feelingActivityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Feeling / Activity'**
  String get feelingActivityTooltip;

  /// No description provided for @locationTooltip.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTooltip;

  /// No description provided for @backgroundColorTooltip.
  ///
  /// In en, this message translates to:
  /// **'Background Color'**
  String get backgroundColorTooltip;

  /// No description provided for @postAudience.
  ///
  /// In en, this message translates to:
  /// **'Post Audience'**
  String get postAudience;

  /// No description provided for @postAudiencePublicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Anyone on or off Lotus Connect can see this post'**
  String get postAudiencePublicSubtitle;

  /// No description provided for @postAudienceFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only people in your accepted friends list'**
  String get postAudienceFriendsSubtitle;

  /// No description provided for @postAudiencePrivateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this post in your timeline'**
  String get postAudiencePrivateSubtitle;

  /// No description provided for @howAreYouFeeling.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get howAreYouFeeling;

  /// No description provided for @searchFeelings.
  ///
  /// In en, this message translates to:
  /// **'Search feelings...'**
  String get searchFeelings;

  /// No description provided for @whereAreYou.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get whereAreYou;

  /// Option to use a custom typed location
  ///
  /// In en, this message translates to:
  /// **'Use \"{location}\"'**
  String useLocation(String location);

  /// No description provided for @replySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent!'**
  String get replySent;

  /// No description provided for @sendMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Send message...'**
  String get sendMessageHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// Time elapsed representation for an event that just occurred
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// Button label to start a livestream
  ///
  /// In en, this message translates to:
  /// **'Go Live'**
  String get goLive;

  /// Timeline filter pill for all posts
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Label for active livestream status
  ///
  /// In en, this message translates to:
  /// **'Live Now'**
  String get liveNow;

  /// Filter chip label for ended livestream replays
  ///
  /// In en, this message translates to:
  /// **'Ended Replays'**
  String get endedReplays;

  /// Title for empty livestream feed
  ///
  /// In en, this message translates to:
  /// **'No live streams right now'**
  String get noLiveStreams;

  /// Subtitle encouraging user to start a live stream
  ///
  /// In en, this message translates to:
  /// **'Be the first to start a live stream and connect with friends!'**
  String get noLiveStreamsPrompt;

  /// Button label to start streaming on empty feed
  ///
  /// In en, this message translates to:
  /// **'Start Streaming Now'**
  String get startStreamingNow;

  /// Badge label indicating a stream has ended
  ///
  /// In en, this message translates to:
  /// **'ENDED'**
  String get streamEnded;

  /// Validation error when stream title is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter a title for your live stream'**
  String get pleaseEnterStreamTitle;

  /// Error message when creating live stream fails
  ///
  /// In en, this message translates to:
  /// **'Failed to start live stream'**
  String get failedToStartLiveStream;

  /// Error message when starting live stream fails with exception
  ///
  /// In en, this message translates to:
  /// **'Failed to go live: {error}'**
  String failedToGoLive(String error);

  /// Placeholder text while camera stream is loading
  ///
  /// In en, this message translates to:
  /// **'Camera initializing...'**
  String get cameraInitializing;

  /// Tooltip for flipping camera
  ///
  /// In en, this message translates to:
  /// **'Flip Camera'**
  String get flipCamera;

  /// Hint text for live stream title input
  ///
  /// In en, this message translates to:
  /// **'Add a title to attract viewers...'**
  String get streamTitleHint;

  /// Label for stream privacy setting
  ///
  /// In en, this message translates to:
  /// **'Privacy:'**
  String get privacyLabel;

  /// Privacy option for private live stream
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privacyPrivate;

  /// Tip describing camera and RTMP broadcast support
  ///
  /// In en, this message translates to:
  /// **'Supports mobile camera & desktop OBS/Streamlabs RTMP ingest'**
  String get rtmpIngestTip;

  /// Call to action button to immediately broadcast live
  ///
  /// In en, this message translates to:
  /// **'GO LIVE NOW'**
  String get goLiveNow;

  /// Title on the dialog shown when a live stream concludes
  ///
  /// In en, this message translates to:
  /// **'Live Stream Ended'**
  String get liveStreamEndedTitle;

  /// Statistic label for live stream duration
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get streamDuration;

  /// Statistic label for highest concurrent viewers
  ///
  /// In en, this message translates to:
  /// **'Peak Viewers'**
  String get peakViewers;

  /// Statistic label for total reactions/likes received
  ///
  /// In en, this message translates to:
  /// **'Total Likes'**
  String get totalLikes;

  /// Statistic label for total unique viewers
  ///
  /// In en, this message translates to:
  /// **'Total Views'**
  String get totalViews;

  /// Button to follow streamer
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// Snackbar notification when stream URL is copied
  ///
  /// In en, this message translates to:
  /// **'Stream link copied to clipboard!'**
  String get streamLinkCopied;

  /// Dialog title confirming if host wants to conclude stream
  ///
  /// In en, this message translates to:
  /// **'End Live Stream?'**
  String get endLiveStreamTitle;

  /// Confirmation message when host attempts to exit stream
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to conclude this live stream?'**
  String get endLiveStreamConfirm;

  /// Action button in dialog confirming stream conclusion
  ///
  /// In en, this message translates to:
  /// **'End Stream'**
  String get endStream;

  /// Status text shown when the other user is typing in chat
  ///
  /// In en, this message translates to:
  /// **'{name} is typing...'**
  String userIsTyping(String name);

  /// Placeholder text for chat input field when chatting with a user
  ///
  /// In en, this message translates to:
  /// **'Message {name}...'**
  String messageUserHint(String name);

  /// Floating banner/button text indicating a new message has arrived
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// Label representing the current user in chat bubble replies
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get senderYou;

  /// Section header for pinned conversations
  ///
  /// In en, this message translates to:
  /// **'PINNED'**
  String get pinnedSection;

  /// Section header for recent conversations
  ///
  /// In en, this message translates to:
  /// **'RECENT'**
  String get recentSection;

  /// Empty state text in private conversations list
  ///
  /// In en, this message translates to:
  /// **'No private chats found.\nTap + to start a chat or pull down to refresh!'**
  String get noPrivateChatsFound;

  /// Subtitle for conversation tile when there are no messages yet
  ///
  /// In en, this message translates to:
  /// **'Tap to resume conversation...'**
  String get tapToResumeConversation;

  /// Prefix for displaying an unsent draft in conversation tile
  ///
  /// In en, this message translates to:
  /// **'Draft: {draft}'**
  String draftPrefix(String draft);

  /// Title for new private conversation dialog
  ///
  /// In en, this message translates to:
  /// **'New User-to-User Chat'**
  String get newUserToUserChat;

  /// Label for recipient user UUID input in start chat dialog
  ///
  /// In en, this message translates to:
  /// **'Recipient User UUID'**
  String get recipientUserUuid;

  /// Hint text for recipient user UUID input
  ///
  /// In en, this message translates to:
  /// **'e.g. friend-uuid-v7'**
  String get recipientUuidHint;

  /// Label for conversation title input in start chat dialog
  ///
  /// In en, this message translates to:
  /// **'Conversation Title'**
  String get conversationTitle;

  /// Hint text for conversation title input
  ///
  /// In en, this message translates to:
  /// **'e.g. Secret Chat'**
  String get conversationTitleHint;

  /// Error message when creating private chat fails
  ///
  /// In en, this message translates to:
  /// **'Failed to start chat with user'**
  String get failedToStartChat;

  /// Button label to confirm and start a new action or chat
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// Tooltip for attaching images in chat
  ///
  /// In en, this message translates to:
  /// **'Attach Image'**
  String get attachImage;

  /// Tooltip for voice input button in chat
  ///
  /// In en, this message translates to:
  /// **'Voice Input'**
  String get voiceInput;

  /// Tooltip for generic attachment button in chat
  ///
  /// In en, this message translates to:
  /// **'Add Attachment'**
  String get addAttachment;

  /// Disclaimer warning that AI responses may contain inaccuracies
  ///
  /// In en, this message translates to:
  /// **'AI MAY PROVIDE INACCURATE DATA. VERIFY CRITICAL INFO.'**
  String get aiDisclaimer;

  /// Name of the AI assistant persona
  ///
  /// In en, this message translates to:
  /// **'Neural AI'**
  String get neuralAi;

  /// Typing indicator status when AI assistant is generating response
  ///
  /// In en, this message translates to:
  /// **'Neural AI is typing...'**
  String get neuralAiIsTyping;

  /// Tooltip for regenerating AI message response
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerate;

  /// Tooltip for starring a message
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get star;

  /// Action button / tooltip to copy text to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Snackbar notification when a chat message is copied
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard'**
  String get messageCopied;

  /// Error placeholder when full screen image fails to load
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get failedToLoadImage;

  /// Error placeholder when full screen video cannot be played
  ///
  /// In en, this message translates to:
  /// **'Unable to play video'**
  String get unableToPlayVideo;

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Lotus Connect'**
  String get appName;

  /// Suffix punctuation or phrase after privacy policy in terms agreement text
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get agreeToTermsSuffix;

  /// Google authentication provider name
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get google;

  /// Apple authentication provider name
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get apple;

  /// Tooltip to unhide/show password
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip to hide password
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Accessibility label for password strength meter
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get passwordStrength;

  /// Error message when login request fails
  ///
  /// In en, this message translates to:
  /// **'Failed to log in'**
  String get failedToLogin;

  /// Error message when register request fails
  ///
  /// In en, this message translates to:
  /// **'Failed to register'**
  String get failedToRegister;

  /// Context menu action to view a contact's profile
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// Fallback display for a user identified by a truncated ID
  ///
  /// In en, this message translates to:
  /// **'User {id}'**
  String userWithId(String id);

  /// Presence status indicating the user is currently offline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Time elapsed representation in minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String minutesAgo(int minutes);

  /// Time elapsed representation in hours
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String hoursAgo(int hours);

  /// Time elapsed representation in days
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String daysAgo(int days);

  /// Tooltip for clearing search text input
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Tooltip for the more options menu button
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Duration format in minutes and seconds
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String callDurationMinutesSeconds(int minutes, int seconds);

  /// Duration format in seconds only
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String callDurationSeconds(int seconds);

  /// Generic edit action label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Generic refresh action label
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Generic retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Posts tab label on profile screen
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get postsTab;

  /// Photos tab label on profile screen
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosTab;

  /// Videos tab label on profile screen
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videosTab;

  /// About tab label on profile screen
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTab;

  /// Snackbar message when profile picture update succeeds
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated'**
  String get profilePictureUpdated;

  /// Snackbar message when profile picture upload fails
  ///
  /// In en, this message translates to:
  /// **'Failed to upload avatar'**
  String get failedToUploadAvatar;

  /// Snackbar message when cover photo update succeeds
  ///
  /// In en, this message translates to:
  /// **'Cover photo updated'**
  String get coverPhotoUpdated;

  /// Snackbar message when cover photo upload fails
  ///
  /// In en, this message translates to:
  /// **'Failed to upload cover photo'**
  String get failedToUploadCover;

  /// Snackbar notification after copying a username
  ///
  /// In en, this message translates to:
  /// **'Copied @{username}'**
  String copiedUsername(String username);

  /// Menu action to copy a username
  ///
  /// In en, this message translates to:
  /// **'Copy @{username}'**
  String copyUsername(String username);

  /// Empty state message for photos grid
  ///
  /// In en, this message translates to:
  /// **'No photos shared yet'**
  String get noPhotosSharedYet;

  /// Empty state message for videos grid
  ///
  /// In en, this message translates to:
  /// **'No videos shared yet'**
  String get noVideosSharedYet;

  /// Timeline filter pill for media posts
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get filterMedia;

  /// Timeline filter pill for video posts
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get filterVideos;

  /// Fallback text when user join date is unknown
  ///
  /// In en, this message translates to:
  /// **'Lotus Connect Member'**
  String get memberJoinedFallback;

  /// Header title for About section
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSectionTitle;

  /// Label for user bio in profile
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bioLabel;

  /// Label for username row in About section
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameRowLabel;

  /// Label for email row in About section
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailRowLabel;

  /// Label for location row in About section
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationRowLabel;

  /// Label for website row in About section
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteRowLabel;

  /// Label for joined date row in About section
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joinedRowLabel;

  /// Button to edit profile details from About section
  ///
  /// In en, this message translates to:
  /// **'Edit profile details'**
  String get editProfileDetails;

  /// Error message when loading a profile fails
  ///
  /// In en, this message translates to:
  /// **'Could not load profile'**
  String get couldNotLoadProfile;

  /// Singular badge label for a close friend
  ///
  /// In en, this message translates to:
  /// **'Close Friend'**
  String get closeFriend;

  /// Stat label for post count in profile header
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get postsStat;

  /// Stat label for photo count in profile header
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosStat;

  /// Action button in profile header to add a story
  ///
  /// In en, this message translates to:
  /// **'Add to story'**
  String get addToStory;

  /// Friendship button label when incoming request is pending
  ///
  /// In en, this message translates to:
  /// **'Respond'**
  String get respondFriendRequest;

  /// Option to accept incoming friend request in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Confirm friend request'**
  String get confirmFriendRequest;

  /// Option to reject/delete incoming friend request in bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Delete request'**
  String get deleteFriendRequest;

  /// Option to choose image from device gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// Option to capture a photo with device camera
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takeAPhoto;

  /// Snackbar notification after successfully updating profile
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccess;

  /// Snackbar error message when profile update fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get failedToUpdateProfile;

  /// Section title for profile picture in edit profile screen
  ///
  /// In en, this message translates to:
  /// **'Profile Picture'**
  String get profilePicture;

  /// Section title for cover photo in edit profile screen
  ///
  /// In en, this message translates to:
  /// **'Cover Photo'**
  String get coverPhoto;

  /// Placeholder hint text for bio input field
  ///
  /// In en, this message translates to:
  /// **'Describe yourself...'**
  String get bioHint;

  /// Section header for profile details / intro
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsSectionTitle;

  /// Input field label for location or hometown
  ///
  /// In en, this message translates to:
  /// **'Location / Hometown'**
  String get locationHometownLabel;

  /// Placeholder hint for location input field
  ///
  /// In en, this message translates to:
  /// **'e.g. Da Nang, Vietnam'**
  String get locationHint;

  /// Placeholder hint for website input field
  ///
  /// In en, this message translates to:
  /// **'https://yourwebsite.com'**
  String get websiteHint;

  /// Button label to save profile changes
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Action button to find friends in friends preview
  ///
  /// In en, this message translates to:
  /// **'Find Friends'**
  String get findFriends;

  /// Button to open all friends bottom sheet
  ///
  /// In en, this message translates to:
  /// **'See all friends'**
  String get seeAllFriends;

  /// Empty state text in friends preview when user has no friends
  ///
  /// In en, this message translates to:
  /// **'No friends to show yet'**
  String get noFriendsToShowYet;

  /// Header title showing friend count in parentheses
  ///
  /// In en, this message translates to:
  /// **'Friends ({count})'**
  String friendsWithCount(int count);

  /// Empty state text in media grid when no items are available
  ///
  /// In en, this message translates to:
  /// **'No media yet'**
  String get noMediaYet;

  /// Location description for user's home location
  ///
  /// In en, this message translates to:
  /// **'Lives in {location}'**
  String livesIn(String location);

  /// Prefix text preceding user location in intro details
  ///
  /// In en, this message translates to:
  /// **'Lives in '**
  String get livesInPrefix;

  /// Profile joined date with month and year
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joinedDate(String date);

  /// Button to edit public details in profile intro section
  ///
  /// In en, this message translates to:
  /// **'Edit public details'**
  String get editPublicDetails;

  /// Display name for English language option in settings
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Display name for Vietnamese language option in settings
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// Display name for Japanese language option in settings
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// Display name for Chinese language option in settings
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// Formatted application version label in settings
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String appVersion(String version);

  /// Header title for the Chills short-video feed screen
  ///
  /// In en, this message translates to:
  /// **'Chills'**
  String get chillsTitle;

  /// Error message displayed when the Chills feed fails to load
  ///
  /// In en, this message translates to:
  /// **'Unable to load Chills'**
  String get unableToLoadChills;

  /// Empty state message when no Chills match the selected hashtag filter
  ///
  /// In en, this message translates to:
  /// **'No Chills found for #{tag}'**
  String noChillsFoundForTag(String tag);

  /// Empty state message when there are no Chills in the feed
  ///
  /// In en, this message translates to:
  /// **'No Chills available yet'**
  String get noChillsAvailableYet;

  /// Button label to clear the active hashtag filter in Chills
  ///
  /// In en, this message translates to:
  /// **'Clear tag filter'**
  String get clearTagFilter;

  /// Action label indicating a Chill or item has been saved/bookmarked
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Label to expand a truncated caption
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get showMore;

  /// Label to collapse an expanded caption
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get showLess;

  /// Fallback audio track title showing original audio and author name
  ///
  /// In en, this message translates to:
  /// **'Original Audio - {author}'**
  String originalAudioByAuthor(String author);

  /// Badge label indicating a Chill is a remix
  ///
  /// In en, this message translates to:
  /// **'Remix'**
  String get remix;

  /// Snackbar message shown when a Chill share link is copied
  ///
  /// In en, this message translates to:
  /// **'Chill link copied to clipboard!'**
  String get chillLinkCopied;

  /// Snackbar message shown when a Chill is deleted
  ///
  /// In en, this message translates to:
  /// **'Chill deleted successfully.'**
  String get chillDeletedSuccess;

  /// Snackbar message shown when deleting a Chill fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete Chill.'**
  String get chillDeleteFailed;

  /// Quick action button label in Home feed bar to create a Chill reel
  ///
  /// In en, this message translates to:
  /// **'Chill'**
  String get chillTabQuickAction;

  /// Screen title and button label to create a new Chill reel
  ///
  /// In en, this message translates to:
  /// **'Create Chill'**
  String get createChill;

  /// Header title on the publish details step when creating a Chill
  ///
  /// In en, this message translates to:
  /// **'New Chill'**
  String get newChill;

  /// Header title when editing an existing Chill reel
  ///
  /// In en, this message translates to:
  /// **'Edit Chill'**
  String get editChill;

  /// Main heading on the Create Chill capture step
  ///
  /// In en, this message translates to:
  /// **'Create a short video'**
  String get chillCaptureHeadline;

  /// Subtitle on the Create Chill capture step
  ///
  /// In en, this message translates to:
  /// **'Record with camera or pick a clip from your gallery to edit like Reels'**
  String get chillCaptureSubtitle;

  /// Primary action label to record a video for a Chill
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get chillRecordVideo;

  /// Subtitle showing the maximum recording length in seconds
  ///
  /// In en, this message translates to:
  /// **'Up to {seconds}s'**
  String chillRecordUpTo(int seconds);

  /// Action label to pick an existing video clip from gallery
  ///
  /// In en, this message translates to:
  /// **'Upload clip'**
  String get chillGalleryUpload;

  /// Side rail label for selecting maximum recording length
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get chillDurationLabel;

  /// Side rail label to switch between front and rear camera
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get chillFlipCamera;

  /// Tool label for audio selection in Chill editor
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get chillAudioTool;

  /// Tool label for text overlay in Chill editor
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get chillTextTool;

  /// Tool label for color filters and effects in Chill editor
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get chillEffectsTool;

  /// Tool label for playback speed adjustment in Chill editor
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get chillSpeedTool;

  /// Tool label for trimming video clip in Chill editor
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get chillTrimTool;

  /// Button label to pick or record a different video clip
  ///
  /// In en, this message translates to:
  /// **'Replace clip'**
  String get chillReplaceClip;

  /// Primary button label advancing from Edit Studio to Share Details
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get chillNextStep;

  /// Default audio label when using the video's original sound
  ///
  /// In en, this message translates to:
  /// **'Original Audio'**
  String get chillOriginalAudio;

  /// Toggle label to mute the original video audio track
  ///
  /// In en, this message translates to:
  /// **'Mute original audio'**
  String get chillMuteOriginalAudio;

  /// Bottom sheet title for picking or customizing Chill audio
  ///
  /// In en, this message translates to:
  /// **'Add audio'**
  String get chillAudioSheetTitle;

  /// Search input placeholder in the Chill audio picker sheet
  ///
  /// In en, this message translates to:
  /// **'Search tracks or moods...'**
  String get chillAudioSearchHint;

  /// Input placeholder for entering a custom audio title
  ///
  /// In en, this message translates to:
  /// **'Custom audio title'**
  String get chillCustomAudioTitle;

  /// Input placeholder for entering a custom audio artist name
  ///
  /// In en, this message translates to:
  /// **'Artist (optional)'**
  String get chillCustomAudioArtist;

  /// Button label to apply a custom audio title and artist
  ///
  /// In en, this message translates to:
  /// **'Use custom audio'**
  String get chillApplyCustomAudio;

  /// Section title for curated background tracks in Chill audio sheet
  ///
  /// In en, this message translates to:
  /// **'Featured sounds'**
  String get chillCuratedTracks;

  /// Header label in the inline video trim panel
  ///
  /// In en, this message translates to:
  /// **'Trim clip'**
  String get chillTrimVideoTitle;

  /// Overlay label on video thumbnail preview to customize cover
  ///
  /// In en, this message translates to:
  /// **'Edit cover'**
  String get chillEditCover;

  /// Bottom sheet title for choosing a Chill cover frame or image
  ///
  /// In en, this message translates to:
  /// **'Select cover'**
  String get chillSelectCoverTitle;

  /// Helper label above the frame scrubber in cover selector sheet
  ///
  /// In en, this message translates to:
  /// **'Drag to pick a frame from your video'**
  String get chillSelectFrameHint;

  /// Button label to choose a custom cover photo from device gallery
  ///
  /// In en, this message translates to:
  /// **'Add from gallery'**
  String get chillAddCoverFromGallery;

  /// Caption text field placeholder on the Chill share screen
  ///
  /// In en, this message translates to:
  /// **'Describe your Chill, add #hashtags...'**
  String get chillCaptionHint;

  /// Section label for Chill hashtags and topic chips
  ///
  /// In en, this message translates to:
  /// **'Hashtags & Topics'**
  String get chillAddTopicsTitle;

  /// Placeholder for adding a custom hashtag chip
  ///
  /// In en, this message translates to:
  /// **'Add a tag (e.g. travel)'**
  String get chillAddTagHint;

  /// Label above suggested hashtag chips
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get chillSuggestedTopics;

  /// Setting row label for selecting Chill audience visibility
  ///
  /// In en, this message translates to:
  /// **'Who can see this Chill?'**
  String get chillAudienceTitle;

  /// Setting row label for tagging a location on a Chill
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get chillLocationTitle;

  /// Switch label controlling whether viewers can comment
  ///
  /// In en, this message translates to:
  /// **'Allow comments'**
  String get chillAllowComments;

  /// Subtitle explaining the allow comments toggle
  ///
  /// In en, this message translates to:
  /// **'Let viewers leave comments on this Chill'**
  String get chillAllowCommentsSubtitle;

  /// Switch label controlling whether others can remix this Chill
  ///
  /// In en, this message translates to:
  /// **'Allow remixing'**
  String get chillAllowRemix;

  /// Subtitle explaining the allow remix toggle
  ///
  /// In en, this message translates to:
  /// **'Let others create remix Chills using your video'**
  String get chillAllowRemixSubtitle;

  /// Primary CTA button label to publish a new Chill
  ///
  /// In en, this message translates to:
  /// **'Share Now'**
  String get chillShareNow;

  /// Primary CTA button label when saving edits to an existing Chill
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get chillSaveChanges;

  /// Progress label while uploading custom Chill cover image
  ///
  /// In en, this message translates to:
  /// **'Uploading cover image...'**
  String get chillUploadingThumbnail;

  /// Progress label while uploading Chill video with percentage
  ///
  /// In en, this message translates to:
  /// **'Uploading video ({percent}%)...'**
  String chillUploadingVideo(int percent);

  /// Progress label while creating Chill record on server
  ///
  /// In en, this message translates to:
  /// **'Publishing your Chill...'**
  String get chillPublishing;

  /// Progress label while updating an existing Chill on server
  ///
  /// In en, this message translates to:
  /// **'Updating your Chill...'**
  String get chillUpdating;

  /// Snackbar message when a Chill is published successfully
  ///
  /// In en, this message translates to:
  /// **'Chill shared successfully!'**
  String get chillSharedSuccess;

  /// Snackbar message when a Chill is updated successfully
  ///
  /// In en, this message translates to:
  /// **'Chill updated successfully!'**
  String get chillUpdatedSuccess;

  /// Error fallback message when publishing a Chill fails
  ///
  /// In en, this message translates to:
  /// **'Failed to share Chill. Please try again.'**
  String get chillShareFailed;

  /// Dialog title confirming discarding an unsaved Chill draft
  ///
  /// In en, this message translates to:
  /// **'Discard Chill?'**
  String get chillDiscardTitle;

  /// Dialog message confirming discarding an unsaved Chill draft
  ///
  /// In en, this message translates to:
  /// **'If you leave now, your edits and selected clip will be lost.'**
  String get chillDiscardMessage;

  /// Banner label shown when creating a remix of another user's Chill
  ///
  /// In en, this message translates to:
  /// **'Remixing @{username}'**
  String chillRemixingAuthor(String username);

  /// Action label to create a remix Chill from an existing Chill
  ///
  /// In en, this message translates to:
  /// **'Remix this Chill'**
  String get chillRemixAction;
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
      <String>['en', 'ja', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
