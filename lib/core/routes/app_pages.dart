import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/shared/widgets/stub_screen.dart';

// Auth
import 'package:your_arena/features/auth/presentation/bindings/auth_binding.dart';
import 'package:your_arena/features/auth/presentation/screens/splash_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/login_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/register_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:your_arena/features/auth/presentation/screens/email_verification_screen.dart';

// Customer
import 'package:your_arena/features/customer/main/presentation/screens/customer_main_screen.dart';
import 'package:your_arena/features/customer/home/presentation/bindings/home_binding.dart';
import 'package:your_arena/features/customer/booking/presentation/bindings/booking_binding.dart';
import 'package:your_arena/features/customer/arena_detail/presentation/screens/arena_detail_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/slot_selection_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/booking_summary_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/payment_instructions_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/screenshot_upload_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/booking_pending_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/my_bookings_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/booking_detail_screen.dart';
import 'package:your_arena/features/customer/booking/presentation/screens/review_arena_screen.dart';
import 'package:your_arena/features/customer/profile/presentation/screens/customer_profile_screen.dart';
import 'package:your_arena/features/customer/profile/presentation/screens/edit_profile_screen.dart';
import 'package:your_arena/features/customer/favorites/presentation/screens/favorites_screen.dart';
import 'package:your_arena/features/customer/chat/presentation/controllers/chat_controller.dart';
import 'package:your_arena/features/customer/chat/presentation/screens/chat_inbox_screen.dart';
import 'package:your_arena/features/customer/chat/presentation/screens/chat_thread_screen.dart';

class AppPages {
  AppPages._();

  static final pages = [
    // ── Auth ────────────────────────────────────────────────────────────────
    GetPage(name: AppRoutes.splash,            page: () => const SplashScreen(),           binding: AuthBinding()),
    GetPage(name: AppRoutes.onboarding,        page: () => const OnboardingScreen(),        binding: AuthBinding()),
    GetPage(name: AppRoutes.roleSelection,     page: () => const RoleSelectionScreen(),     binding: AuthBinding()),
    GetPage(name: AppRoutes.login,             page: () => const LoginScreen(),             binding: AuthBinding()),
    GetPage(name: AppRoutes.register,          page: () => const RegisterScreen(),          binding: AuthBinding()),
    GetPage(name: AppRoutes.forgotPassword,    page: () => const ForgotPasswordScreen(),    binding: AuthBinding()),
    GetPage(name: AppRoutes.emailVerification, page: () => const EmailVerificationScreen(), binding: AuthBinding()),

    // ── Customer ─────────────────────────────────────────────────────────────
    GetPage(
      name: AppRoutes.customerMain,
      page: () => const CustomerMainScreen(),
      bindings: [
        HomeBinding(),
        BookingBinding(),
        BindingsBuilder(() => Get.lazyPut<ChatController>(() => ChatController(), fenix: true)),
      ],
    ),
    GetPage(name: AppRoutes.arenaDetail,         page: () => const ArenaDetailScreen(),        binding: BookingBinding()),
    GetPage(name: AppRoutes.slotSelection,        page: () => const SlotSelectionScreen(),      binding: BookingBinding()),
    GetPage(name: AppRoutes.bookingSummary,       page: () => const BookingSummaryScreen(),     binding: BookingBinding()),
    GetPage(name: AppRoutes.paymentInstructions,  page: () => const PaymentInstructionsScreen(),binding: BookingBinding()),
    GetPage(name: AppRoutes.screenshotUpload,     page: () => const ScreenshotUploadScreen(),   binding: BookingBinding()),
    GetPage(name: AppRoutes.bookingPending,       page: () => const BookingPendingScreen()),
    GetPage(name: AppRoutes.bookingDetail,        page: () => const BookingDetailScreen(),      binding: BookingBinding()),
    GetPage(name: AppRoutes.reviewArena,          page: () => const ReviewArenaScreen(),        binding: BookingBinding()),
    GetPage(name: AppRoutes.favorites,            page: () => const FavoritesScreen(),          binding: HomeBinding()),
    GetPage(name: AppRoutes.editProfile,          page: () => const EditProfileScreen()),
    GetPage(name: AppRoutes.chatInbox,  page: () => const ChatInboxScreen()),
    GetPage(name: AppRoutes.chatThread, page: () => const ChatThreadScreen()),
    GetPage(name: AppRoutes.customerNotifications,page: () => const StubScreen(title: 'Notifications')),
    GetPage(name: AppRoutes.allReviews,           page: () => const StubScreen(title: 'All Reviews')),
    GetPage(name: AppRoutes.bookingConfirmation,  page: () => const StubScreen(title: 'Booking Confirmation')),
    GetPage(name: AppRoutes.bookingQr,            page: () => const StubScreen(title: 'Booking QR')),
    GetPage(name: AppRoutes.customerProfile,      page: () => const CustomerProfileScreen()),

    // ── Owner ─────────────────────────────────────────────────────────────────
    GetPage(name: AppRoutes.ownerMain,          page: () => const StubScreen(title: 'Owner Dashboard')),
    GetPage(name: AppRoutes.ownerDashboard,     page: () => const StubScreen(title: 'Dashboard')),
    GetPage(name: AppRoutes.ownerAnalytics,     page: () => const StubScreen(title: 'Analytics')),
    GetPage(name: AppRoutes.arenaSetup,         page: () => const StubScreen(title: 'Arena Setup')),
    GetPage(name: AppRoutes.ownerBookings,      page: () => const StubScreen(title: 'Bookings')),
    GetPage(name: AppRoutes.ownerEarnings,      page: () => const StubScreen(title: 'Earnings')),
    GetPage(name: AppRoutes.ownerProfile,       page: () => const StubScreen(title: 'Owner Profile')),

    // ── Admin ─────────────────────────────────────────────────────────────────
    GetPage(name: AppRoutes.adminMain,          page: () => const StubScreen(title: 'Admin Panel')),
    GetPage(name: AppRoutes.adminDashboard,     page: () => const StubScreen(title: 'Admin Dashboard')),
    GetPage(name: AppRoutes.pendingArenas,      page: () => const StubScreen(title: 'Pending Arenas')),
    GetPage(name: AppRoutes.allCustomers,       page: () => const StubScreen(title: 'All Customers')),
    GetPage(name: AppRoutes.allOwners,          page: () => const StubScreen(title: 'All Owners')),
    GetPage(name: AppRoutes.revenueDashboard,   page: () => const StubScreen(title: 'Revenue')),
    GetPage(name: AppRoutes.platformSettings,   page: () => const StubScreen(title: 'Settings')),
  ];
}
