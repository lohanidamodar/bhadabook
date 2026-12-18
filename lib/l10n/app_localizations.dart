import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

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
    Locale('ne'),
  ];

  /// The app name, shown in the title bar and the About screen
  ///
  /// In en, this message translates to:
  /// **'BhadaBook'**
  String get appTitle;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get navLedger;

  /// No description provided for @navMeter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get navMeter;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This screen is a placeholder. Replace it with the real thing.'**
  String get comingSoonBody;

  /// No description provided for @ledgerSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Collection'**
  String get ledgerSummaryTitle;

  /// No description provided for @ledgerExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get ledgerExpected;

  /// No description provided for @ledgerCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get ledgerCollected;

  /// No description provided for @ledgerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get ledgerRemaining;

  /// No description provided for @ledgerRoomsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 room} other{{count} rooms}}'**
  String ledgerRoomsCount(int count);

  /// No description provided for @ledgerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet'**
  String get ledgerEmptyTitle;

  /// No description provided for @ledgerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first rental room to start tracking monthly rent and electricity sub-meter units.'**
  String get ledgerEmptyBody;

  /// No description provided for @ledgerSelectRoomPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a room to inspect its bill breakdown and meter history.'**
  String get ledgerSelectRoomPrompt;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get statusPartial;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @roomTitle.
  ///
  /// In en, this message translates to:
  /// **'Room {number}'**
  String roomTitle(String number);

  /// No description provided for @roomFloorAndNumber.
  ///
  /// In en, this message translates to:
  /// **'{floor} · Room {number}'**
  String roomFloorAndNumber(String floor, String number);

  /// No description provided for @roomAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add room'**
  String get roomAddAction;

  /// No description provided for @roomAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add room (Ctrl+K)'**
  String get roomAddTooltip;

  /// No description provided for @roomAddDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Room'**
  String get roomAddDialogTitle;

  /// No description provided for @roomFloorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get roomFloorLabel;

  /// No description provided for @roomFloorHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Second Floor'**
  String get roomFloorHint;

  /// No description provided for @roomNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Room number'**
  String get roomNumberLabel;

  /// No description provided for @roomNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 203'**
  String get roomNumberHint;

  /// No description provided for @roomTenantLabel.
  ///
  /// In en, this message translates to:
  /// **'Tenant name'**
  String get roomTenantLabel;

  /// No description provided for @roomTenantHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ramesh Adhikari'**
  String get roomTenantHint;

  /// No description provided for @roomBaseRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent (Rs.)'**
  String get roomBaseRentLabel;

  /// No description provided for @roomRatePerUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Electricity rate (Rs./unit)'**
  String get roomRatePerUnitLabel;

  /// No description provided for @roomWaterFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Water fee (Rs.)'**
  String get roomWaterFeeLabel;

  /// No description provided for @roomWasteFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Waste fee (Rs.)'**
  String get roomWasteFeeLabel;

  /// No description provided for @roomInitialMeterLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting meter reading (kWh)'**
  String get roomInitialMeterLabel;

  /// No description provided for @roomPreviousDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous due (Rs.)'**
  String get roomPreviousDueLabel;

  /// No description provided for @roomAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Room {number} added'**
  String roomAddedToast(String number);

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @validationNonNegativeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 or more'**
  String get validationNonNegativeNumber;

  /// No description provided for @validationPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount'**
  String get validationPositiveNumber;

  /// No description provided for @billBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill Breakdown'**
  String get billBreakdownTitle;

  /// No description provided for @billBaseRent.
  ///
  /// In en, this message translates to:
  /// **'Base rent'**
  String get billBaseRent;

  /// No description provided for @billElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity ({units} units × {rate})'**
  String billElectricity(String units, String rate);

  /// No description provided for @billWaterFee.
  ///
  /// In en, this message translates to:
  /// **'Water fee'**
  String get billWaterFee;

  /// No description provided for @billWasteFee.
  ///
  /// In en, this message translates to:
  /// **'Waste fee'**
  String get billWasteFee;

  /// No description provided for @billPreviousDue.
  ///
  /// In en, this message translates to:
  /// **'Previous due'**
  String get billPreviousDue;

  /// No description provided for @billTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get billTotalDue;

  /// No description provided for @billPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billPaidAmount;

  /// No description provided for @billRemainingBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance carry-forward'**
  String get billRemainingBalance;

  /// No description provided for @billUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'{units} units'**
  String billUnitsLabel(String units);

  /// No description provided for @billMeterRange.
  ///
  /// In en, this message translates to:
  /// **'{previous} → {current} kWh'**
  String billMeterRange(String previous, String current);

  /// No description provided for @meterHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Meter History'**
  String get meterHistoryTitle;

  /// No description provided for @meterHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No readings recorded yet.'**
  String get meterHistoryEmpty;

  /// No description provided for @meterQuickEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Meter Entry'**
  String get meterQuickEntryTitle;

  /// No description provided for @meterQuickEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick meter entry'**
  String get meterQuickEntryTooltip;

  /// No description provided for @meterSelectRoom.
  ///
  /// In en, this message translates to:
  /// **'Select room'**
  String get meterSelectRoom;

  /// No description provided for @meterPreviousReading.
  ///
  /// In en, this message translates to:
  /// **'Previous reading'**
  String get meterPreviousReading;

  /// No description provided for @meterCurrentReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'New meter reading (kWh)'**
  String get meterCurrentReadingLabel;

  /// No description provided for @meterPaymentReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment received (Rs.)'**
  String get meterPaymentReceivedLabel;

  /// No description provided for @meterMarkFullPaid.
  ///
  /// In en, this message translates to:
  /// **'Fill full amount'**
  String get meterMarkFullPaid;

  /// No description provided for @meterSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save reading & payment'**
  String get meterSaveAction;

  /// No description provided for @meterSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Updated Room {number}'**
  String meterSavedToast(String number);

  /// No description provided for @meterLivePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Bill Preview'**
  String get meterLivePreviewTitle;

  /// No description provided for @meterErrorLowerThanPrevious.
  ///
  /// In en, this message translates to:
  /// **'New reading cannot be lower than previous reading ({previous} kWh).'**
  String meterErrorLowerThanPrevious(String previous);

  /// No description provided for @meterErrorNegativePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment cannot be negative.'**
  String get meterErrorNegativePayment;

  /// No description provided for @meterOpenForRoom.
  ///
  /// In en, this message translates to:
  /// **'Enter new reading'**
  String get meterOpenForRoom;

  /// No description provided for @recordPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPaymentTitle;

  /// No description provided for @recordPaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Update payment'**
  String get recordPaymentAction;

  /// No description provided for @paymentUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Payment updated for Room {number}'**
  String paymentUpdatedToast(String number);

  /// No description provided for @copyForViberAction.
  ///
  /// In en, this message translates to:
  /// **'Copy for Viber/WhatsApp'**
  String get copyForViberAction;

  /// No description provided for @copiedForViberToast.
  ///
  /// In en, this message translates to:
  /// **'Bill summary copied for Viber/WhatsApp'**
  String get copiedForViberToast;

  /// No description provided for @viberGreeting.
  ///
  /// In en, this message translates to:
  /// **'Namaste {tenant},'**
  String viberGreeting(String tenant);

  /// No description provided for @viberHeader.
  ///
  /// In en, this message translates to:
  /// **'BhadaBook Rent Bill — {month}'**
  String viberHeader(String month);

  /// No description provided for @viberRoomLine.
  ///
  /// In en, this message translates to:
  /// **'Room: {floor} · Room {number}'**
  String viberRoomLine(String floor, String number);

  /// No description provided for @viberMeterLine.
  ///
  /// In en, this message translates to:
  /// **'Sub-meter: {previous} → {current} ({units} units × {rate})'**
  String viberMeterLine(
    String previous,
    String current,
    String units,
    String rate,
  );

  /// No description provided for @viberFooter.
  ///
  /// In en, this message translates to:
  /// **'Thank you! — Sent via BhadaBook'**
  String get viberFooter;

  /// No description provided for @toggleThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch light/dark theme'**
  String get toggleThemeTooltip;

  /// No description provided for @resetDemoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get resetDemoDataTitle;

  /// No description provided for @resetDemoDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the 4 sample Kathmandu rooms'**
  String get resetDemoDataSubtitle;

  /// No description provided for @resetDemoDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace your current rooms and meter entries with the 4 sample Kathmandu rooms?'**
  String get resetDemoDataConfirm;

  /// No description provided for @resetDemoDataToast.
  ///
  /// In en, this message translates to:
  /// **'Demo data restored'**
  String get resetDemoDataToast;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccent;

  /// No description provided for @settingsThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeMode;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get themeSystem;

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

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageNepali.
  ///
  /// In en, this message translates to:
  /// **'Nepali'**
  String get languageNepali;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textSizeLarger;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get accentForest;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentMauve.
  ///
  /// In en, this message translates to:
  /// **'Mauve'**
  String get accentMauve;

  /// No description provided for @accentSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get accentSlate;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutPrivacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What we collect, and what we don\'t'**
  String get aboutPrivacyPolicySubtitle;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @aboutLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Third-party packages this app uses'**
  String get aboutLicensesSubtitle;

  /// No description provided for @aboutShare.
  ///
  /// In en, this message translates to:
  /// **'Share BhadaBook'**
  String get aboutShare;

  /// No description provided for @aboutShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell someone who\'d find it useful'**
  String get aboutShareSubtitle;

  /// No description provided for @aboutShareMessage.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been using BhadaBook — you might like it too.'**
  String get aboutShareMessage;

  /// No description provided for @aboutRate.
  ///
  /// In en, this message translates to:
  /// **'Rate BhadaBook'**
  String get aboutRate;

  /// No description provided for @aboutRateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A rating genuinely helps'**
  String get aboutRateSubtitle;

  /// No description provided for @aboutMoreApps.
  ///
  /// In en, this message translates to:
  /// **'More apps'**
  String get aboutMoreApps;

  /// No description provided for @aboutMoreAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Other apps we make'**
  String get aboutMoreAppsSubtitle;

  /// No description provided for @aboutSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get aboutSupport;

  /// No description provided for @aboutSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **''**
  String get aboutSupportSubtitle;

  /// No description provided for @aboutSupportSubject.
  ///
  /// In en, this message translates to:
  /// **'BhadaBook support'**
  String get aboutSupportSubject;

  /// No description provided for @errorCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {target}'**
  String errorCouldNotOpen(String target);

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what works and what doesn\'t'**
  String get settingsFeedbackSubtitle;

  /// No description provided for @settingsDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnostics;

  /// No description provided for @settingsDiagnosticsBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recent error} other{{count} recent errors}}'**
  String settingsDiagnosticsBody(int count);

  /// No description provided for @settingsDiagnosticsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to report'**
  String get settingsDiagnosticsNone;

  /// No description provided for @diagnosticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No errors recorded'**
  String get diagnosticsEmpty;

  /// No description provided for @diagnosticsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When something goes wrong, it is collected here so you can send us the details.'**
  String get diagnosticsEmptyBody;

  /// No description provided for @diagnosticsShare.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get diagnosticsShare;

  /// No description provided for @diagnosticsShareSubject.
  ///
  /// In en, this message translates to:
  /// **'BhadaBook diagnostics'**
  String get diagnosticsShareSubject;

  /// No description provided for @diagnosticsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get diagnosticsClear;

  /// No description provided for @diagnosticsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all recorded errors?'**
  String get diagnosticsClearConfirm;

  /// No description provided for @diagnosticsSeenTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{seen once} other{seen {count} times}}'**
  String diagnosticsSeenTimes(int count);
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
