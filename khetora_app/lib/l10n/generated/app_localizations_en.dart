// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Khetora';

  @override
  String get selectLanguage => 'Select your language';

  @override
  String get continueButton => 'Continue';

  @override
  String get enterMobileNumber => 'Enter your mobile number';

  @override
  String get mobileNumberHint => '10-digit mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String enterOtpSentTo(String phoneNumber) {
    return 'Enter the 6-digit code sent to $phoneNumber';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get home => 'Home';

  @override
  String get leaseLand => 'Lease Land';

  @override
  String get rentEquipment => 'Rent Equipment';

  @override
  String get sellCrop => 'Sell Crop';

  @override
  String get buyCrop => 'Buy Crop';

  @override
  String get todaysMandiPrices => 'Today\'s Mandi Prices';

  @override
  String get latestListings => 'Latest Listings';

  @override
  String get searchHint => 'Search land, equipment, crops...';

  @override
  String get weather => 'Weather';

  @override
  String get sevenDayForecast => '7-Day Forecast';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sunset => 'Sunset';

  @override
  String get agricultureTip => 'Farming Tip';

  @override
  String get landListings => 'Land Listings';

  @override
  String get equipmentListings => 'Equipment for Rent';

  @override
  String get cropListings => 'Crop Marketplace';

  @override
  String get createListing => 'Create Listing';

  @override
  String get callOwner => 'Call Owner';

  @override
  String get chatNow => 'Chat';

  @override
  String get viewOnMap => 'View on Map';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get share => 'Share';

  @override
  String get district => 'District';

  @override
  String get state => 'State';

  @override
  String get village => 'Village';

  @override
  String get area => 'Area (acres)';

  @override
  String get expectedRent => 'Expected Rent per Acre';

  @override
  String get leaseDuration => 'Lease Duration';

  @override
  String get irrigation => 'Irrigation';

  @override
  String get waterSource => 'Water Source';

  @override
  String get soilType => 'Soil Type';

  @override
  String get roadAccess => 'Road Access';

  @override
  String get previousCrop => 'Previous Crop';

  @override
  String get description => 'Description';

  @override
  String get chat => 'Chat';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get myListings => 'My Listings';

  @override
  String get savedListings => 'Saved Listings';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get language => 'Language';

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get retry => 'Retry';

  @override
  String get noListingsFound => 'No listings found';

  @override
  String get tryAdjustingFilters => 'Try adjusting your search or filters';

  @override
  String get photos => 'Photos';

  @override
  String get videos => 'Videos';

  @override
  String get submit => 'Submit';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get harvestDate => 'Harvest Date';

  @override
  String get category => 'Category';

  @override
  String get nearMe => 'Near Me';

  @override
  String get filters => 'Filters';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get clearFilters => 'Clear Filters';
}
