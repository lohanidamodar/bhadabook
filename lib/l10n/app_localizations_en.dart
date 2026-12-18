// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BhadaBook';

  @override
  String get navLedger => 'Ledger';

  @override
  String get navMeter => 'Meter';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionOk => 'OK';

  @override
  String get actionClose => 'Close';

  @override
  String get actionSave => 'Save';

  @override
  String get actionAdd => 'Add';

  @override
  String get comingSoon => 'Nothing here yet';

  @override
  String get comingSoonBody =>
      'This screen is a placeholder. Replace it with the real thing.';

  @override
  String get ledgerSummaryTitle => 'Monthly Collection';

  @override
  String get ledgerExpected => 'Expected';

  @override
  String get ledgerCollected => 'Collected';

  @override
  String get ledgerRemaining => 'Remaining';

  @override
  String ledgerRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '1 room',
    );
    return '$_temp0';
  }

  @override
  String get ledgerEmptyTitle => 'No rooms yet';

  @override
  String get ledgerEmptyBody =>
      'Add your first rental room to start tracking monthly rent and electricity sub-meter units.';

  @override
  String get ledgerSelectRoomPrompt =>
      'Select a room to inspect its bill breakdown and meter history.';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String roomTitle(String number) {
    return 'Room $number';
  }

  @override
  String roomFloorAndNumber(String floor, String number) {
    return '$floor · Room $number';
  }

  @override
  String get roomAddAction => 'Add room';

  @override
  String get roomAddTooltip => 'Add room (Ctrl+K)';

  @override
  String get roomAddDialogTitle => 'Add New Room';

  @override
  String get roomFloorLabel => 'Floor';

  @override
  String get roomFloorHint => 'e.g. Second Floor';

  @override
  String get roomNumberLabel => 'Room number';

  @override
  String get roomNumberHint => 'e.g. 203';

  @override
  String get roomTenantLabel => 'Tenant name';

  @override
  String get roomTenantHint => 'e.g. Ramesh Adhikari';

  @override
  String get roomBaseRentLabel => 'Monthly rent (Rs.)';

  @override
  String get roomRatePerUnitLabel => 'Electricity rate (Rs./unit)';

  @override
  String get roomWaterFeeLabel => 'Water fee (Rs.)';

  @override
  String get roomWasteFeeLabel => 'Waste fee (Rs.)';

  @override
  String get roomInitialMeterLabel => 'Starting meter reading (kWh)';

  @override
  String get roomPreviousDueLabel => 'Previous due (Rs.)';

  @override
  String roomAddedToast(String number) {
    return 'Room $number added';
  }

  @override
  String get validationRequired => 'Required';

  @override
  String get validationNonNegativeNumber => 'Enter 0 or more';

  @override
  String get validationPositiveNumber => 'Enter a positive amount';

  @override
  String get billBreakdownTitle => 'Bill Breakdown';

  @override
  String get billBaseRent => 'Base rent';

  @override
  String billElectricity(String units, String rate) {
    return 'Electricity ($units units × $rate)';
  }

  @override
  String get billWaterFee => 'Water fee';

  @override
  String get billWasteFee => 'Waste fee';

  @override
  String get billPreviousDue => 'Previous due';

  @override
  String get billTotalDue => 'Total due';

  @override
  String get billPaidAmount => 'Paid';

  @override
  String get billRemainingBalance => 'Balance carry-forward';

  @override
  String billUnitsLabel(String units) {
    return '$units units';
  }

  @override
  String billMeterRange(String previous, String current) {
    return '$previous → $current kWh';
  }

  @override
  String get meterHistoryTitle => 'Meter History';

  @override
  String get meterHistoryEmpty => 'No readings recorded yet.';

  @override
  String get meterQuickEntryTitle => 'Quick Meter Entry';

  @override
  String get meterQuickEntryTooltip => 'Quick meter entry';

  @override
  String get meterSelectRoom => 'Select room';

  @override
  String get meterPreviousReading => 'Previous reading';

  @override
  String get meterCurrentReadingLabel => 'New meter reading (kWh)';

  @override
  String get meterPaymentReceivedLabel => 'Payment received (Rs.)';

  @override
  String get meterMarkFullPaid => 'Fill full amount';

  @override
  String get meterSaveAction => 'Save reading & payment';

  @override
  String meterSavedToast(String number) {
    return 'Updated Room $number';
  }

  @override
  String get meterLivePreviewTitle => 'Live Bill Preview';

  @override
  String meterErrorLowerThanPrevious(String previous) {
    return 'New reading cannot be lower than previous reading ($previous kWh).';
  }

  @override
  String get meterErrorNegativePayment => 'Payment cannot be negative.';

  @override
  String get meterOpenForRoom => 'Enter new reading';

  @override
  String get recordPaymentTitle => 'Record Payment';

  @override
  String get recordPaymentAction => 'Update payment';

  @override
  String paymentUpdatedToast(String number) {
    return 'Payment updated for Room $number';
  }

  @override
  String get copyForViberAction => 'Copy for Viber/WhatsApp';

  @override
  String get copiedForViberToast => 'Bill summary copied for Viber/WhatsApp';

  @override
  String viberGreeting(String tenant) {
    return 'Namaste $tenant,';
  }

  @override
  String viberHeader(String month) {
    return 'BhadaBook Rent Bill — $month';
  }

  @override
  String viberRoomLine(String floor, String number) {
    return 'Room: $floor · Room $number';
  }

  @override
  String viberMeterLine(
    String previous,
    String current,
    String units,
    String rate,
  ) {
    return 'Sub-meter: $previous → $current ($units units × $rate)';
  }

  @override
  String get viberFooter => 'Thank you! — Sent via BhadaBook';

  @override
  String get toggleThemeTooltip => 'Switch light/dark theme';

  @override
  String get resetDemoDataTitle => 'Reset demo data';

  @override
  String get resetDemoDataSubtitle => 'Restore the 4 sample Kathmandu rooms';

  @override
  String get resetDemoDataConfirm =>
      'Replace your current rooms and meter entries with the 4 sample Kathmandu rooms?';

  @override
  String get resetDemoDataToast => 'Demo data restored';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAccent => 'Accent colour';

  @override
  String get settingsThemeMode => 'Theme';

  @override
  String get themeSystem => 'Match device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Match device';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'Nepali';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeDefault => 'Default';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeLarger => 'Larger';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentForest => 'Forest';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentMauve => 'Mauve';

  @override
  String get accentSlate => 'Slate';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'What we collect, and what we don\'t';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get aboutLicensesSubtitle => 'Third-party packages this app uses';

  @override
  String get aboutShare => 'Share BhadaBook';

  @override
  String get aboutShareSubtitle => 'Tell someone who\'d find it useful';

  @override
  String get aboutShareMessage =>
      'I\'ve been using BhadaBook — you might like it too.';

  @override
  String get aboutRate => 'Rate BhadaBook';

  @override
  String get aboutRateSubtitle => 'A rating genuinely helps';

  @override
  String get aboutMoreApps => 'More apps';

  @override
  String get aboutMoreAppsSubtitle => 'Other apps we make';

  @override
  String get aboutSupport => 'Contact support';

  @override
  String get aboutSupportSubtitle => '';

  @override
  String get aboutSupportSubject => 'BhadaBook support';

  @override
  String errorCouldNotOpen(String target) {
    return 'Couldn\'t open $target';
  }

  @override
  String get settingsFeedback => 'Send feedback';

  @override
  String get settingsFeedbackSubtitle => 'Tell us what works and what doesn\'t';

  @override
  String get settingsDiagnostics => 'Diagnostics';

  @override
  String settingsDiagnosticsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recent errors',
      one: '1 recent error',
    );
    return '$_temp0';
  }

  @override
  String get settingsDiagnosticsNone => 'Nothing to report';

  @override
  String get diagnosticsEmpty => 'No errors recorded';

  @override
  String get diagnosticsEmptyBody =>
      'When something goes wrong, it is collected here so you can send us the details.';

  @override
  String get diagnosticsShare => 'Share report';

  @override
  String get diagnosticsShareSubject => 'BhadaBook diagnostics';

  @override
  String get diagnosticsClear => 'Clear';

  @override
  String get diagnosticsClearConfirm => 'Clear all recorded errors?';

  @override
  String diagnosticsSeenTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seen $count times',
      one: 'seen once',
    );
    return '$_temp0';
  }
}
