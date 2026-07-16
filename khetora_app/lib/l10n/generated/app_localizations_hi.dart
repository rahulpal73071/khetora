// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'खेतोरा';

  @override
  String get selectLanguage => 'अपनी भाषा चुनें';

  @override
  String get continueButton => 'जारी रखें';

  @override
  String get enterMobileNumber => 'अपना मोबाइल नंबर दर्ज करें';

  @override
  String get mobileNumberHint => '10 अंकों का मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get verifyOtp => 'OTP सत्यापित करें';

  @override
  String enterOtpSentTo(String phoneNumber) {
    return '$phoneNumber पर भेजा गया 6 अंकों का कोड दर्ज करें';
  }

  @override
  String get resendOtp => 'OTP फिर से भेजें';

  @override
  String get home => 'होम';

  @override
  String get leaseLand => 'ज़मीन लीज़ पर लें';

  @override
  String get rentEquipment => 'उपकरण किराए पर लें';

  @override
  String get sellCrop => 'फसल बेचें';

  @override
  String get buyCrop => 'फसल खरीदें';

  @override
  String get todaysMandiPrices => 'आज के मंडी भाव';

  @override
  String get latestListings => 'नवीनतम सूचियाँ';

  @override
  String get searchHint => 'ज़मीन, उपकरण, फसल खोजें...';

  @override
  String get weather => 'मौसम';

  @override
  String get sevenDayForecast => '7-दिन का पूर्वानुमान';

  @override
  String get humidity => 'नमी';

  @override
  String get wind => 'हवा';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get sunset => 'सूर्यास्त';

  @override
  String get agricultureTip => 'खेती सुझाव';

  @override
  String get landListings => 'ज़मीन की सूची';

  @override
  String get equipmentListings => 'किराए के उपकरण';

  @override
  String get cropListings => 'फसल बाज़ार';

  @override
  String get createListing => 'सूची बनाएं';

  @override
  String get callOwner => 'मालिक को कॉल करें';

  @override
  String get chatNow => 'चैट करें';

  @override
  String get viewOnMap => 'नक्शे पर देखें';

  @override
  String get save => 'सहेजें';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get share => 'साझा करें';

  @override
  String get district => 'ज़िला';

  @override
  String get state => 'राज्य';

  @override
  String get village => 'गाँव';

  @override
  String get area => 'क्षेत्रफल (एकड़)';

  @override
  String get expectedRent => 'प्रति एकड़ अपेक्षित किराया';

  @override
  String get leaseDuration => 'लीज़ अवधि';

  @override
  String get irrigation => 'सिंचाई';

  @override
  String get waterSource => 'जल स्रोत';

  @override
  String get soilType => 'मिट्टी का प्रकार';

  @override
  String get roadAccess => 'सड़क सुविधा';

  @override
  String get previousCrop => 'पिछली फसल';

  @override
  String get description => 'विवरण';

  @override
  String get chat => 'चैट';

  @override
  String get typeMessage => 'संदेश लिखें...';

  @override
  String get notifications => 'सूचनाएं';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get myListings => 'मेरी सूचियाँ';

  @override
  String get savedListings => 'सहेजी गई सूचियाँ';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get language => 'भाषा';

  @override
  String get noInternetConnection => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get noListingsFound => 'कोई सूची नहीं मिली';

  @override
  String get tryAdjustingFilters => 'अपनी खोज या फ़िल्टर बदलकर देखें';

  @override
  String get photos => 'फ़ोटो';

  @override
  String get videos => 'वीडियो';

  @override
  String get submit => 'जमा करें';

  @override
  String get price => 'कीमत';

  @override
  String get quantity => 'मात्रा';

  @override
  String get harvestDate => 'कटाई की तारीख';

  @override
  String get category => 'श्रेणी';

  @override
  String get nearMe => 'मेरे पास';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get applyFilters => 'फ़िल्टर लागू करें';

  @override
  String get clearFilters => 'फ़िल्टर हटाएं';
}
