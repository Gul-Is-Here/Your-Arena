import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/errors/app_exception.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/shared/models/user_model.dart';
import 'package:your_arena/shared/repositories/interfaces/i_auth_repository.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  AuthController — Phase 2 Firebase Auth
///
///  Handles:
///    • Email + password sign-in / register
///    • Google Sign-In
///    • Apple Sign-In (iOS / macOS)
///    • Email verification (send + check)
///    • Password reset
///    • Role-based routing driven by UserModel.role from Firestore
///
///  Admin accounts are login-only — register() blocks the 'admin' role.
/// ─────────────────────────────────────────────────────────────────────────────

class AuthController extends GetxController {
  // ── Repository ─────────────────────────────────────────────────────────────
  late final IAuthRepository _auth;

  // ── Form keys ─────────────────────────────────────────────────────────────
  final loginFormKey    = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();
  final forgotFormKey   = GlobalKey<FormState>();

  // ── Text controllers ──────────────────────────────────────────────────────
  final emailCtrl    = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl  = TextEditingController();
  final nameCtrl     = TextEditingController();
  final phoneCtrl    = TextEditingController();

  // ── Observables ───────────────────────────────────────────────────────────
  final isLoading      = false.obs;
  final selectedRole   = 'customer'.obs; // 'customer' | 'owner' | 'admin'
  final showPassword   = false.obs;
  final showConfirm    = false.obs;
  final emailSent      = false.obs;
  final selectedCity   = ''.obs;

  /// Holds the signed-in user across the auth flow (e.g. after register,
  /// before email verification completes).
  final currentUser = Rxn<UserModel>();

  // ── Password helpers for TextFields (ValueNotifier interface) ─────────────
  late final _showPasswordNotifier = _RxBoolNotifier(showPassword);
  late final _showConfirmNotifier  = _RxBoolNotifier(showConfirm);
  ValueNotifier<bool> get showPasswordNotifier => _showPasswordNotifier;
  ValueNotifier<bool> get showConfirmNotifier  => _showConfirmNotifier;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _auth = Get.find<IAuthRepository>();
  }

  // ── Role selector (UI demo/real) ──────────────────────────────────────────

  void selectRole(String role) => selectedRole.value = role;

  // ── Email + password sign-in ──────────────────────────────────────────────

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final user = await _auth.signIn(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
      );
      currentUser.value = user;
      _navigateByRole(user.role);
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[login] ERROR: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[login] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Register ──────────────────────────────────────────────────────────────

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    // Admin accounts are created via Firebase Console only
    if (selectedRole.value == 'admin') {
      AppSnackbar.error(
        'Admin accounts are assigned by the platform.\nPlease use the login screen.',
      );
      return;
    }

    isLoading.value = true;
    try {
      final user = await _auth.register(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
        name: nameCtrl.text.trim(),
        phone: phoneCtrl.text.trim(),
        city: selectedCity.value,
        role: selectedRole.value,
      );
      currentUser.value = user;
      // Repository already sent the verification email
      Get.toNamed(
        AppRoutes.emailVerification,
        arguments: {'email': emailCtrl.text.trim()},
      );
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[register] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[register] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    try {
      final user = await _auth.signInWithGoogle();
      currentUser.value = user;
      _navigateByRole(user.role);
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[loginWithGoogle] AppException: $e\n$st');
      if (e.message != 'Google sign-in was cancelled.') {
        AppSnackbar.error(e.message);
      }
    } catch (e, st) {
      // ignore: avoid_print
      print('[loginWithGoogle] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Apple Sign-In ─────────────────────────────────────────────────────────

  Future<void> loginWithApple() async {
    isLoading.value = true;
    try {
      final user = await _auth.signInWithApple();
      currentUser.value = user;
      _navigateByRole(user.role);
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[loginWithApple] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[loginWithApple] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Password reset ────────────────────────────────────────────────────────

  Future<void> sendPasswordReset() async {
    if (!forgotFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      await _auth.sendPasswordReset(emailCtrl.text.trim());
      emailSent.value = true;
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[sendPasswordReset] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[sendPasswordReset] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Email verification ────────────────────────────────────────────────────

  Future<void> checkVerification() async {
    isLoading.value = true;
    try {
      final verified = await _auth.refreshAndCheckEmailVerified();
      if (verified) {
        final user = currentUser.value;
        _navigateByRole(user?.role ?? selectedRole.value);
      } else {
        AppSnackbar.warning(
          "Email not verified yet. Please check your inbox and click the link.",
        );
      }
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[checkVerification] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[checkVerification] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendVerificationEmail() async {
    isLoading.value = true;
    try {
      await _auth.sendEmailVerification();
      AppSnackbar.success('Verification email sent!');
    } on AppException catch (e, st) {
      // ignore: avoid_print
      print('[resendVerificationEmail] AppException: $e\n$st');
      AppSnackbar.error(e.message);
    } catch (e, st) {
      // ignore: avoid_print
      print('[resendVerificationEmail] UNEXPECTED: $e\n$st');
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ── Navigation helpers ────────────────────────────────────────────────────

  void _navigateByRole(String role) {
    switch (role) {
      case 'owner': Get.offAllNamed(AppRoutes.ownerMain);    break;
      case 'admin': Get.offAllNamed(AppRoutes.adminMain);    break;
      default:      Get.offAllNamed(AppRoutes.customerMain); break;
    }
  }

  // ── Sign-out ──────────────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Ignore sign-out errors — always clear local state and navigate
    } finally {
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.roleSelection);
    }
  }

  void goToRegister()       => Get.toNamed(AppRoutes.register);
  void goToLogin()          => Get.toNamed(AppRoutes.login);
  void goToForgotPassword() => Get.toNamed(AppRoutes.forgotPassword);

  // ── Dispose ───────────────────────────────────────────────────────────────

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    _showPasswordNotifier.dispose();
    _showConfirmNotifier.dispose();
    super.onClose();
  }
}

/// Bridge: makes RxBool work as a ValueNotifier<bool> for AppTextField.password
class _RxBoolNotifier extends ValueNotifier<bool> {
  _RxBoolNotifier(this._rx) : super(_rx.value) {
    ever(_rx, (v) { value = v; });
  }
  final RxBool _rx;
  @override
  set value(bool v) {
    _rx.value = v;
    super.value = v;
  }
}
