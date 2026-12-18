// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'BhadaBook';

  @override
  String get navLedger => 'खाता';

  @override
  String get navMeter => 'मिटर';

  @override
  String get navSettings => 'सेटिङ';

  @override
  String get actionRetry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get actionCancel => 'रद्द गर्नुहोस्';

  @override
  String get actionConfirm => 'पुष्टि गर्नुहोस्';

  @override
  String get actionOk => 'ठिक छ';

  @override
  String get actionClose => 'बन्द गर्नुहोस्';

  @override
  String get actionSave => 'सुरक्षित गर्नुहोस्';

  @override
  String get actionAdd => 'थप्नुहोस्';

  @override
  String get comingSoon => 'यहाँ अहिलेसम्म केही छैन';

  @override
  String get comingSoonBody =>
      'यो स्क्रिन नमुना मात्र हो। यसलाई वास्तविक सामग्रीले बदल्नुहोस्।';

  @override
  String get ledgerSummaryTitle => 'मासिक असुली';

  @override
  String get ledgerExpected => 'अपेक्षित';

  @override
  String get ledgerCollected => 'सङ्कलित';

  @override
  String get ledgerRemaining => 'बाँकी';

  @override
  String ledgerRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कोठाहरू',
      one: '१ कोठा',
    );
    return '$_temp0';
  }

  @override
  String get ledgerEmptyTitle => 'कुनै कोठा छैन';

  @override
  String get ledgerEmptyBody =>
      'मासिक भाडा र बिजुली सब-मिटर युनिट हिसाब राख्न पहिलो कोठा थप्नुहोस्।';

  @override
  String get ledgerSelectRoomPrompt =>
      'बिल विवरण र मिटर इतिहास हेर्न कोठा छान्नुहोस्।';

  @override
  String get statusPaid => 'तिरेको';

  @override
  String get statusPartial => 'आंशिक';

  @override
  String get statusUnpaid => 'बाँकी';

  @override
  String roomTitle(String number) {
    return 'कोठा $number';
  }

  @override
  String roomFloorAndNumber(String floor, String number) {
    return '$floor · कोठा $number';
  }

  @override
  String get roomAddAction => 'कोठा थप्नुहोस्';

  @override
  String get roomAddTooltip => 'कोठा थप्नुहोस् (Ctrl+K)';

  @override
  String get roomAddDialogTitle => 'नयाँ कोठा थप्नुहोस्';

  @override
  String get roomFloorLabel => 'तल्ला';

  @override
  String get roomFloorHint => 'जस्तै: दोस्रो तल्ला';

  @override
  String get roomNumberLabel => 'कोठा नम्बर';

  @override
  String get roomNumberHint => 'जस्तै: 203';

  @override
  String get roomTenantLabel => 'बहालवालाको नाम';

  @override
  String get roomTenantHint => 'जस्तै: रमेश अधिकारी';

  @override
  String get roomBaseRentLabel => 'मासिक भाडा (Rs.)';

  @override
  String get roomRatePerUnitLabel => 'बिजुली दर (Rs./युनिट)';

  @override
  String get roomWaterFeeLabel => 'पानी शुल्क (Rs.)';

  @override
  String get roomWasteFeeLabel => 'फोहोर शुल्क (Rs.)';

  @override
  String get roomInitialMeterLabel => 'सुरुको मिटर रिडिङ (kWh)';

  @override
  String get roomPreviousDueLabel => 'अघिल्लो बाँकी (Rs.)';

  @override
  String roomAddedToast(String number) {
    return 'कोठा $number थपियो';
  }

  @override
  String get validationRequired => 'आवश्यक छ';

  @override
  String get validationNonNegativeNumber => '० वा सोभन्दा बढी लेख्नुहोस्';

  @override
  String get validationPositiveNumber => 'सकारात्मक रकम लेख्नुहोस्';

  @override
  String get billBreakdownTitle => 'बिल विवरण';

  @override
  String get billBaseRent => 'मासिक भाडा';

  @override
  String billElectricity(String units, String rate) {
    return 'बिजुली ($units युनिट × $rate)';
  }

  @override
  String get billWaterFee => 'पानी शुल्क';

  @override
  String get billWasteFee => 'फोहोर शुल्क';

  @override
  String get billPreviousDue => 'अघिल्लो बाँकी';

  @override
  String get billTotalDue => 'जम्मा तिर्नुपर्ने';

  @override
  String get billPaidAmount => 'तिरेको रकम';

  @override
  String get billRemainingBalance => 'अर्को महिनामा सार्ने बाँकी';

  @override
  String billUnitsLabel(String units) {
    return '$units युनिट';
  }

  @override
  String billMeterRange(String previous, String current) {
    return '$previous → $current kWh';
  }

  @override
  String get meterHistoryTitle => 'मिटर इतिहास';

  @override
  String get meterHistoryEmpty => 'अहिलेसम्म कुनै रिडिङ अभिलेख छैन।';

  @override
  String get meterQuickEntryTitle => 'द्रुत मिटर प्रविष्टि';

  @override
  String get meterQuickEntryTooltip => 'द्रुत मिटर प्रविष्टि';

  @override
  String get meterSelectRoom => 'कोठा छान्नुहोस्';

  @override
  String get meterPreviousReading => 'अघिल्लो रिडिङ';

  @override
  String get meterCurrentReadingLabel => 'नयाँ मिटर रिडिङ (kWh)';

  @override
  String get meterPaymentReceivedLabel => 'प्राप्त भुक्तानी (Rs.)';

  @override
  String get meterMarkFullPaid => 'पूरा रकम भर्नुहोस्';

  @override
  String get meterSaveAction => 'रिडिङ र भुक्तानी सुरक्षित गर्नुहोस्';

  @override
  String meterSavedToast(String number) {
    return 'कोठा $number अद्यावधिक भयो';
  }

  @override
  String get meterLivePreviewTitle => 'तत्काल बिल पूर्वावलोकन';

  @override
  String meterErrorLowerThanPrevious(String previous) {
    return 'नयाँ रिडिङ अघिल्लो रिडिङ ($previous kWh) भन्दा कम हुन सक्दैन।';
  }

  @override
  String get meterErrorNegativePayment => 'भुक्तानी ऋणात्मक हुन सक्दैन।';

  @override
  String get meterOpenForRoom => 'नयाँ रिडिङ राख्नुहोस्';

  @override
  String get recordPaymentTitle => 'भुक्तानी अभिलेख';

  @override
  String get recordPaymentAction => 'भुक्तानी अद्यावधिक';

  @override
  String paymentUpdatedToast(String number) {
    return 'कोठा $number को भुक्तानी अद्यावधिक भयो';
  }

  @override
  String get copyForViberAction => 'Viber/WhatsApp को लागि कपी';

  @override
  String get copiedForViberToast => 'Viber/WhatsApp को लागि बिल विवरण कपी भयो';

  @override
  String viberGreeting(String tenant) {
    return 'नमस्ते $tenant,';
  }

  @override
  String viberHeader(String month) {
    return 'BhadaBook भाडा बिल — $month';
  }

  @override
  String viberRoomLine(String floor, String number) {
    return 'कोठा: $floor · कोठा $number';
  }

  @override
  String viberMeterLine(
    String previous,
    String current,
    String units,
    String rate,
  ) {
    return 'सब-मिटर: $previous → $current ($units युनिट × $rate)';
  }

  @override
  String get viberFooter => 'धन्यवाद! — BhadaBook बाट पठाइएको';

  @override
  String get toggleThemeTooltip => 'उज्यालो/अँध्यारो थिम बदल्नुहोस्';

  @override
  String get resetDemoDataTitle => 'नमुना डाटा रिसेट गर्नुहोस्';

  @override
  String get resetDemoDataSubtitle =>
      '४ काठमाडौँ नमुना कोठाहरू पुनर्स्थापना गर्नुहोस्';

  @override
  String get resetDemoDataConfirm =>
      'हालका कोठाहरू र मिटर प्रविष्टिहरू हटाएर ४ काठमाडौँ नमुना कोठाहरू पुनर्स्थापना गर्ने?';

  @override
  String get resetDemoDataToast => 'नमुना डाटा पुनर्स्थापना भयो';

  @override
  String get settingsTitle => 'सेटिङ';

  @override
  String get settingsAppearance => 'रूपरङ';

  @override
  String get settingsGeneral => 'सामान्य';

  @override
  String get settingsAbout => 'बारेमा';

  @override
  String get settingsAccent => 'मुख्य रङ';

  @override
  String get settingsThemeMode => 'थिम';

  @override
  String get themeSystem => 'यन्त्रअनुसार';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageSystem => 'यन्त्रअनुसार';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get settingsTextSize => 'अक्षरको आकार';

  @override
  String get textSizeSmall => 'सानो';

  @override
  String get textSizeDefault => 'सामान्य';

  @override
  String get textSizeLarge => 'ठूलो';

  @override
  String get textSizeLarger => 'अझ ठूलो';

  @override
  String get accentIndigo => 'नीलो';

  @override
  String get accentTeal => 'हरियो-नीलो';

  @override
  String get accentForest => 'वन हरियो';

  @override
  String get accentAmber => 'पहेँलो';

  @override
  String get accentCoral => 'सुन्तले';

  @override
  String get accentRose => 'गुलाबी';

  @override
  String get accentMauve => 'बैजनी';

  @override
  String get accentSlate => 'खरानी';

  @override
  String get aboutTitle => 'बारेमा';

  @override
  String aboutVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get aboutPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'हामी के सङ्कलन गर्छौं, र के गर्दैनौं';

  @override
  String get aboutLicenses => 'खुला स्रोत अनुमतिपत्र';

  @override
  String get aboutLicensesSubtitle => 'यो एपले प्रयोग गर्ने अन्य प्याकेजहरू';

  @override
  String get aboutShare => 'BhadaBook साझा गर्नुहोस्';

  @override
  String get aboutShareSubtitle => 'उपयोगी लाग्ने कसैलाई भन्नुहोस्';

  @override
  String get aboutShareMessage =>
      'म BhadaBook प्रयोग गर्दै छु — तपाईंलाई पनि मन पर्न सक्छ।';

  @override
  String get aboutRate => 'BhadaBook लाई मूल्याङ्कन गर्नुहोस्';

  @override
  String get aboutRateSubtitle => 'तपाईंको मूल्याङ्कनले साँच्चै मद्दत गर्छ';

  @override
  String get aboutMoreApps => 'अन्य एपहरू';

  @override
  String get aboutMoreAppsSubtitle => 'हामीले बनाएका अन्य एपहरू';

  @override
  String get aboutSupport => 'सहयोगका लागि सम्पर्क';

  @override
  String get aboutSupportSubtitle => '';

  @override
  String get aboutSupportSubject => 'BhadaBook सहयोग';

  @override
  String errorCouldNotOpen(String target) {
    return '$target खोल्न सकिएन';
  }

  @override
  String get settingsFeedback => 'प्रतिक्रिया पठाउनुहोस्';

  @override
  String get settingsFeedbackSubtitle =>
      'के राम्रो छ र के छैन, हामीलाई भन्नुहोस्';

  @override
  String get settingsDiagnostics => 'निदान';

  @override
  String settingsDiagnosticsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हालैका त्रुटिहरू',
      one: '१ हालैको त्रुटि',
    );
    return '$_temp0';
  }

  @override
  String get settingsDiagnosticsNone => 'बताउनुपर्ने केही छैन';

  @override
  String get diagnosticsEmpty => 'कुनै त्रुटि अभिलेख छैन';

  @override
  String get diagnosticsEmptyBody =>
      'केही बिग्रिएमा त्यसको विवरण यहाँ जम्मा हुन्छ, ताकि तपाईं हामीलाई पठाउन सक्नुहोस्।';

  @override
  String get diagnosticsShare => 'प्रतिवेदन साझा गर्नुहोस्';

  @override
  String get diagnosticsShareSubject => 'BhadaBook निदान';

  @override
  String get diagnosticsClear => 'हटाउनुहोस्';

  @override
  String get diagnosticsClearConfirm => 'अभिलेख भएका सबै त्रुटि हटाउने?';

  @override
  String diagnosticsSeenTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पटक देखियो',
      one: 'एक पटक देखियो',
    );
    return '$_temp0';
  }
}
