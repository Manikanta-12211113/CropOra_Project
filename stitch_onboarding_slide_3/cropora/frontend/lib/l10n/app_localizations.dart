import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('pa'),
    Locale('ta'),
    Locale('te')
  ];

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, User!'**
  String get helloUser;

  /// No description provided for @agriculturalTools.
  ///
  /// In en, this message translates to:
  /// **'Agricultural Tools'**
  String get agriculturalTools;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @soilAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil Analysis'**
  String get soilAnalysisTitle;

  /// No description provided for @soilAnalysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check NPK & pH levels'**
  String get soilAnalysisSubtitle;

  /// No description provided for @cropSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Suggest'**
  String get cropSuggestTitle;

  /// No description provided for @cropSuggestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI plant advice'**
  String get cropSuggestSubtitle;

  /// No description provided for @fertilizerTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fertilizerTitle;

  /// No description provided for @fertilizerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optimal dosage info'**
  String get fertilizerSubtitle;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Past scan history'**
  String get reportsSubtitle;

  /// No description provided for @weeklyInsight.
  ///
  /// In en, this message translates to:
  /// **'Weekly Insight'**
  String get weeklyInsight;

  /// No description provided for @reviewData.
  ///
  /// In en, this message translates to:
  /// **'REVIEW DATA'**
  String get reviewData;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email Notifications'**
  String get emailNotifications;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login to access your agricultural tools'**
  String get loginSubtitle;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or Mobile Number'**
  String get emailOrPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'OTP (Enter 123456)'**
  String get otpHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @signinWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signinWithGoogle;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get fillAllFields;

  /// No description provided for @smartFarming.
  ///
  /// In en, this message translates to:
  /// **'SMART FARMING WITH AI'**
  String get smartFarming;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up to start your smart farming journey'**
  String get signupSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Up / Send OTP'**
  String get signupButton;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. OTP sent to your email.'**
  String get accountCreated;

  /// No description provided for @registrationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Registration successful. Please login.'**
  String get registrationSuccessful;

  /// No description provided for @aiAgronomist.
  ///
  /// In en, this message translates to:
  /// **'AI Agronomist'**
  String get aiAgronomist;

  /// No description provided for @fetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location...'**
  String get fetchingLocation;

  /// No description provided for @liveForecast.
  ///
  /// In en, this message translates to:
  /// **'LIVE FORECAST'**
  String get liveForecast;

  /// No description provided for @fetchingWeather.
  ///
  /// In en, this message translates to:
  /// **'Fetching live weather...'**
  String get fetchingWeather;

  /// No description provided for @seeAllToolsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'See all tools coming soon'**
  String get seeAllToolsComingSoon;

  /// No description provided for @chatWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am CropOra\'s AI Assistant. How can I help you with your farming today?'**
  String get chatWelcome;

  /// No description provided for @chatError.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t process this right now.'**
  String get chatError;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please try again.'**
  String get connectionError;

  /// No description provided for @krishiBot.
  ///
  /// In en, this message translates to:
  /// **'KrishiBot AI'**
  String get krishiBot;

  /// No description provided for @farmingExpert.
  ///
  /// In en, this message translates to:
  /// **'Farming expert • Always active'**
  String get farmingExpert;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about crops, soil, pests, schemes...'**
  String get chatHint;

  /// No description provided for @quickQuestions.
  ///
  /// In en, this message translates to:
  /// **'💡 Quick Questions:'**
  String get quickQuestions;

  /// No description provided for @soilDataInput.
  ///
  /// In en, this message translates to:
  /// **'Soil Data Input'**
  String get soilDataInput;

  /// No description provided for @helpDocsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Help docs coming soon'**
  String get helpDocsComingSoon;

  /// No description provided for @enterSoilResults.
  ///
  /// In en, this message translates to:
  /// **'Enter your soil test results for the most accurate AI crop recommendation.'**
  String get enterSoilResults;

  /// No description provided for @nutrientsNPK.
  ///
  /// In en, this message translates to:
  /// **'Nutrients (NPK)'**
  String get nutrientsNPK;

  /// No description provided for @mgkg.
  ///
  /// In en, this message translates to:
  /// **'MG/KG'**
  String get mgkg;

  /// No description provided for @nitrogen.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen (N)'**
  String get nitrogen;

  /// No description provided for @phosphorus.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus (P)'**
  String get phosphorus;

  /// No description provided for @potassium.
  ///
  /// In en, this message translates to:
  /// **'Potassium (K)'**
  String get potassium;

  /// No description provided for @phLevel.
  ///
  /// In en, this message translates to:
  /// **'pH Level'**
  String get phLevel;

  /// No description provided for @neutral.
  ///
  /// In en, this message translates to:
  /// **'NEUTRAL'**
  String get neutral;

  /// No description provided for @acidic.
  ///
  /// In en, this message translates to:
  /// **'Acidic'**
  String get acidic;

  /// No description provided for @alkaline.
  ///
  /// In en, this message translates to:
  /// **'Alkaline'**
  String get alkaline;

  /// No description provided for @envFactors.
  ///
  /// In en, this message translates to:
  /// **'Environment Factors'**
  String get envFactors;

  /// No description provided for @liveData.
  ///
  /// In en, this message translates to:
  /// **'LIVE DATA'**
  String get liveData;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'TEMPERATURE'**
  String get temperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'HUMIDITY'**
  String get humidity;

  /// No description provided for @rainfall.
  ///
  /// In en, this message translates to:
  /// **'ANNUAL RAINFALL'**
  String get rainfall;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @calculateFertility.
  ///
  /// In en, this message translates to:
  /// **'Calculate Fertility'**
  String get calculateFertility;

  /// No description provided for @analyzeSoil.
  ///
  /// In en, this message translates to:
  /// **'Analyze Soil'**
  String get analyzeSoil;

  /// No description provided for @analyzingNPK.
  ///
  /// In en, this message translates to:
  /// **'Analyzing NPK levels...'**
  String get analyzingNPK;

  /// No description provided for @synthesizingData.
  ///
  /// In en, this message translates to:
  /// **'Synthesizing environment data...'**
  String get synthesizingData;

  /// No description provided for @queryingML.
  ///
  /// In en, this message translates to:
  /// **'Querying ML models...'**
  String get queryingML;

  /// No description provided for @pleaseWaitAI.
  ///
  /// In en, this message translates to:
  /// **'Please wait while our AI processes your soil data...'**
  String get pleaseWaitAI;

  /// No description provided for @analysisResults.
  ///
  /// In en, this message translates to:
  /// **'Analysis Results'**
  String get analysisResults;

  /// No description provided for @fertilityReport.
  ///
  /// In en, this message translates to:
  /// **'Fertility Report'**
  String get fertilityReport;

  /// No description provided for @fertilizerGuide.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Guide'**
  String get fertilizerGuide;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved to History'**
  String get reportSaved;

  /// No description provided for @soilHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Soil Health Score'**
  String get soilHealthScore;

  /// No description provided for @highlyFertile.
  ///
  /// In en, this message translates to:
  /// **'Highly Fertile'**
  String get highlyFertile;

  /// No description provided for @aiRecommendedCrop.
  ///
  /// In en, this message translates to:
  /// **'AI RECOMMENDED CROP'**
  String get aiRecommendedCrop;

  /// No description provided for @matchConfidence.
  ///
  /// In en, this message translates to:
  /// **'Match Confidence'**
  String get matchConfidence;

  /// No description provided for @otherMatches.
  ///
  /// In en, this message translates to:
  /// **'Other Top Matches'**
  String get otherMatches;

  /// No description provided for @match.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get match;

  /// No description provided for @fertilizerAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Advisory'**
  String get fertilizerAdvisory;

  /// No description provided for @shopComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Shop coming soon'**
  String get shopComingSoon;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @appSchedule.
  ///
  /// In en, this message translates to:
  /// **'Application Schedule'**
  String get appSchedule;

  /// No description provided for @organicAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Organic Alternatives'**
  String get organicAlternatives;

  /// No description provided for @organicDbComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Organic DB coming soon'**
  String get organicDbComingSoon;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'VIEW ALL'**
  String get viewAll;

  /// No description provided for @safetyHandling.
  ///
  /// In en, this message translates to:
  /// **'Safety & Handling'**
  String get safetyHandling;

  /// No description provided for @wearGloves.
  ///
  /// In en, this message translates to:
  /// **'Wear Gloves'**
  String get wearGloves;

  /// No description provided for @checkWeather.
  ///
  /// In en, this message translates to:
  /// **'Check Weather'**
  String get checkWeather;

  /// No description provided for @irrigateAfter.
  ///
  /// In en, this message translates to:
  /// **'Irrigate After'**
  String get irrigateAfter;

  /// No description provided for @keepAway.
  ///
  /// In en, this message translates to:
  /// **'Keep Away'**
  String get keepAway;

  /// No description provided for @applyMixLogged.
  ///
  /// In en, this message translates to:
  /// **'Apply Mix logged'**
  String get applyMixLogged;

  /// No description provided for @applyMix.
  ///
  /// In en, this message translates to:
  /// **'Apply Mix'**
  String get applyMix;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'en',
        'hi',
        'kn',
        'ml',
        'pa',
        'ta',
        'te'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
