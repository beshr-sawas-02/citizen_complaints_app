import 'package:get/get.dart';
import '../views/splash/splash_view.dart';
import '../views/onboarding/onboarding_view.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/home/home_view.dart';
import '../views/complaints/complaints_list_view.dart';
import '../views/complaints/complaint_details_view.dart';
import '../views/complaints/create_complaint_view.dart';
import '../views/notifications/notifications_view.dart';
import '../views/profile/profile_view.dart';
import '../views/profile/edit_profile_view.dart';
import '../views/profile/change_password_view.dart';
import '../views/ratings/my_ratings_view.dart';
import '../views/main/main_view.dart';
import '../bindings/home_binding.dart';
import '../bindings/complaints_binding.dart';
import '../bindings/notifications_binding.dart';
import '../bindings/profile_binding.dart';
import '../bindings/ratings_binding.dart';

class AppRoutes {
  AppRoutes._();

  // Route names
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String home = '/home';
  static const String complaints = '/complaints';
  static const String complaintDetails = '/complaint-details';
  static const String createComplaint = '/create-complaint';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String myRatings = '/my-ratings';

  // Pages
  static List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: onboarding,
      page: () => const OnboardingView(),
    ),
    GetPage(
      name: login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: register,
      page: () => const RegisterView(),
    ),
    GetPage(
      name: main,
      page: () => const MainView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: complaints,
      page: () => const ComplaintsListView(),
      binding: ComplaintsBinding(),
    ),
    GetPage(
      name: complaintDetails,
      page: () => const ComplaintDetailsView(),
      binding: ComplaintsBinding(),
    ),
    GetPage(
      name: createComplaint,
      page: () => const CreateComplaintView(),
      binding: ComplaintsBinding(),
    ),
    GetPage(
      name: notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: changePassword,
      page: () => const ChangePasswordView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: myRatings,
      page: () => const MyRatingsView(),
      binding: RatingsBinding(),
    ),
  ];
}