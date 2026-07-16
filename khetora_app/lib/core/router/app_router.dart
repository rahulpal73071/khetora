import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/language_select_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/phone_login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/conversation_list_screen.dart';
import '../../features/equipment_rental/presentation/screens/create_equipment_listing_screen.dart';
import '../../features/equipment_rental/presentation/screens/equipment_detail_screen.dart';
import '../../features/equipment_rental/presentation/screens/equipment_list_screen.dart';
import '../../features/home/presentation/screens/home_shell_screen.dart';
import '../../features/land_leasing/presentation/screens/create_land_listing_screen.dart';
import '../../features/land_leasing/presentation/screens/land_detail_screen.dart';
import '../../features/land_leasing/presentation/screens/land_list_screen.dart';
import '../../features/land_leasing/presentation/screens/land_map_screen.dart';
import '../../features/map/presentation/screens/nearby_map_screen.dart';
import '../../features/marketplace/presentation/screens/create_crop_listing_screen.dart';
import '../../features/marketplace/presentation/screens/crop_detail_screen.dart';
import '../../features/marketplace/presentation/screens/crop_list_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/my_listings_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/saved_listings_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/search/presentation/screens/global_search_screen.dart';
import '../../features/mandi/presentation/screens/mandi_screen.dart';
import '../../features/weather/presentation/screens/weather_screen.dart';
import '../cache/hive_service.dart';

/// Route names centralized as constants to avoid stringly-typed navigation bugs.
class AppRoutes {
  AppRoutes._();
  static const languageSelect = '/language-select';
  static const phoneLogin = '/login';
  static const otp = '/otp';
  static const home = '/';
  static const landList = '/land';
  static const landDetail = '/land/:id';
  static const createLandListing = '/land/create';
  static const landMap = '/land/map';
  static const equipmentList = '/equipment';
  static const equipmentDetail = '/equipment/:id';
  static const createEquipmentListing = '/equipment/create';
  static const cropList = '/crops';
  static const cropDetail = '/crops/:id';
  static const createCropListing = '/crops/create';
  static const conversations = '/chat';
  static const chatRoom = '/chat/:conversationId';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const search = '/search';
  static const nearbyMap = '/map';
  static const myListings = '/profile/my-listings';
  static const savedListingsPath = '/profile/saved-listings';
  static const weather = '/weather';
  static const mandi = '/mandi';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: HiveService.hasSeenLanguageSelect ? AppRoutes.home : AppRoutes.languageSelect,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final loggingIn = state.matchedLocation == AppRoutes.phoneLogin || state.matchedLocation == AppRoutes.otp;
      final selectingLanguage = state.matchedLocation == AppRoutes.languageSelect;

      if (!authState.isAuthenticated && !loggingIn && !selectingLanguage) {
        return AppRoutes.phoneLogin;
      }
      if (authState.isAuthenticated && (loggingIn || selectingLanguage)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.languageSelect, builder: (_, __) => const LanguageSelectScreen()),
      GoRoute(path: AppRoutes.phoneLogin, builder: (_, __) => const PhoneLoginScreen()),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, state) => OtpScreen(phoneNumber: state.extra as String? ?? ''),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeShellScreen()),

      GoRoute(path: AppRoutes.landList, builder: (_, __) => const LandListScreen()),
      GoRoute(
        path: AppRoutes.landDetail,
        builder: (_, state) => LandDetailScreen(listingId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(path: AppRoutes.createLandListing, builder: (_, __) => const CreateLandListingScreen()),
      GoRoute(path: AppRoutes.landMap, builder: (_, __) => const LandMapScreen()),

      GoRoute(path: AppRoutes.equipmentList, builder: (_, __) => const EquipmentListScreen()),
      GoRoute(
        path: AppRoutes.equipmentDetail,
        builder: (_, state) => EquipmentDetailScreen(listingId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(path: AppRoutes.createEquipmentListing, builder: (_, __) => const CreateEquipmentListingScreen()),

      GoRoute(path: AppRoutes.cropList, builder: (_, __) => const CropListScreen()),
      GoRoute(
        path: AppRoutes.cropDetail,
        builder: (_, state) => CropDetailScreen(listingId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(path: AppRoutes.createCropListing, builder: (_, __) => const CreateCropListingScreen()),

      GoRoute(path: AppRoutes.conversations, builder: (_, __) => const ConversationListScreen()),
      GoRoute(
        path: AppRoutes.chatRoom,
        builder: (_, state) => ChatScreen(
          conversationId: int.parse(state.pathParameters['conversationId']!),
          otherUserName: (state.extra as Map?)?['otherUserName'] as String? ?? '',
        ),
      ),

      GoRoute(path: AppRoutes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
      GoRoute(path: AppRoutes.editProfile, builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: AppRoutes.settings, builder: (_, __) => const SettingsScreen()),
      GoRoute(path: AppRoutes.search, builder: (_, __) => const GlobalSearchScreen()),
      GoRoute(path: AppRoutes.nearbyMap, builder: (_, __) => const NearbyMapScreen()),
      GoRoute(path: AppRoutes.myListings, builder: (_, __) => const MyListingsScreen()),
      GoRoute(path: AppRoutes.savedListingsPath, builder: (_, __) => const SavedListingsScreen()),
      GoRoute(path: AppRoutes.weather, builder: (_, __) => const WeatherScreen()),
      GoRoute(path: AppRoutes.mandi, builder: (_, __) => const MandiScreen()),
    ],
  );
});
