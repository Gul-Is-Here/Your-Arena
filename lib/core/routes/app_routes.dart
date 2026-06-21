class AppRoutes {
  AppRoutes._();

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const splash             = '/';
  static const onboarding         = '/onboarding';
  static const roleSelection      = '/role-selection';
  static const login              = '/login';
  static const register           = '/register';
  static const forgotPassword     = '/forgot-password';
  static const emailVerification  = '/email-verification';

  // ── Customer ───────────────────────────────────────────────────────────────
  static const customerMain       = '/customer';
  static const arenaDetail        = '/customer/arena-detail';
  static const favorites          = '/customer/favorites';
  static const slotSelection      = '/customer/slot-selection';
  static const bookingSummary     = '/customer/booking-summary';
  static const paymentInstructions= '/customer/payment-instructions';
  static const screenshotUpload   = '/customer/screenshot-upload';
  static const bookingPending     = '/customer/booking-pending';
  static const bookingConfirmation= '/customer/booking-confirmation';
  static const bookingDetail      = '/customer/booking-detail';
  static const bookingQr          = '/customer/booking-qr';
  static const reviewArena        = '/customer/review-arena';
  static const allReviews         = '/customer/all-reviews';
  static const customerProfile    = '/customer/profile';
  static const editProfile        = '/customer/edit-profile';
  static const customerNotifications = '/customer/notifications';
  static const chatInbox             = '/customer/chat';
  static const chatThread            = '/customer/chat/thread';

  // ── Owner ──────────────────────────────────────────────────────────────────
  static const ownerMain          = '/owner';
  static const ownerDashboard     = '/owner/dashboard';
  static const ownerAnalytics     = '/owner/analytics';
  static const arenaSetup         = '/owner/arena-setup';
  static const viewArena          = '/owner/view-arena';
  static const blackoutDates      = '/owner/blackout-dates';
  static const ownerBookings      = '/owner/bookings';
  static const ownerBookingDetail = '/owner/booking-detail';
  static const ownerQrScanner     = '/owner/qr-scanner';
  static const ownerEarnings      = '/owner/earnings';
  static const ownerChatInbox     = '/owner/chat';
  static const ownerChatThread    = '/owner/chat/thread';
  static const ownerProfile       = '/owner/profile';
  static const featureArena       = '/owner/feature-arena';
  static const arenaEdit          = '/owner/arena-edit';

  // ── Admin ──────────────────────────────────────────────────────────────────
  static const adminMain          = '/admin';
  static const adminDashboard     = '/admin/dashboard';
  static const pendingArenas      = '/admin/pending-arenas';
  static const allCustomers       = '/admin/customers';
  static const allOwners          = '/admin/owners';
  static const allBookings        = '/admin/bookings';
  static const revenueDashboard   = '/admin/revenue';
  static const platformSettings   = '/admin/settings';
  static const adminArenaDetail      = '/admin/arena-detail';
  static const adminOwnerDetail      = '/admin/owner-detail';
  static const adminFeaturedRequests = '/admin/featured-requests';
  static const adminFeaturedDetail   = '/admin/featured-detail';
}
