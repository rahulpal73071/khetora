/// All REST endpoints, relative to [AppConstants.apiBaseUrl]. Keeping these
/// centralized means a backend route rename is a one-line change here
/// instead of a project-wide find/replace.
class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login/';
  static const String logout = '/auth/logout/';
  static const String me = '/auth/me/';
  static const String fcmToken = '/auth/fcm-token/';
  static const String savedListings = '/auth/saved-listings/';
  static String savedListingDelete(int id) => '/auth/saved-listings/$id/';

  // Land leasing
  static const String landListings = '/land-leasing/listings/';
  static String landListingDetail(int id) => '/land-leasing/listings/$id/';
  static String landListingMarkLeased(int id) => '/land-leasing/listings/$id/mark-leased/';
  static const String myLandListings = '/land-leasing/my-listings/';

  // Equipment rental
  static const String equipmentListings = '/equipment/listings/';
  static String equipmentListingDetail(int id) => '/equipment/listings/$id/';
  static const String myEquipmentListings = '/equipment/my-listings/';

  // Marketplace
  static const String cropListings = '/marketplace/listings/';
  static String cropListingDetail(int id) => '/marketplace/listings/$id/';
  static const String myCropListings = '/marketplace/my-listings/';

  // Weather
  static const String weather = '/weather/';

  // Mandi prices
  static const String mandiPrices = '/mandi-prices/';

  // Chat
  static const String conversations = '/chat/conversations/';
  static const String startConversation = '/chat/conversations/start/';
  static String conversationMessages(int conversationId) => '/chat/conversations/$conversationId/messages/';

  // Notifications
  static const String notifications = '/notifications/';
  static const String unreadNotificationCount = '/notifications/unread-count/';
  static String markNotificationRead(int id) => '/notifications/$id/mark-read/';
  static const String markAllNotificationsRead = '/notifications/mark-all-read/';
}
