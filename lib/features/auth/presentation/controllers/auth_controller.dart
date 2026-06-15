import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/routes/app_routes.dart';
import 'package:your_arena/shared/widgets/app_snackbar.dart';

/// ─────────────────────────────────────────────────────────────────────────────
///  AuthController — Phase 1 Mock
///
///  Phase 5: replace _mockDelay with Firebase Auth calls.
/// ─────────────────────────────────────────────────────────────────────────────

class AuthController extends GetxController {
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

  // ── Password helpers for TextFields (ValueNotifier interface) ─────────────
  late final _showPasswordNotifier = _RxBoolNotifier(showPassword);
  late final _showConfirmNotifier  = _RxBoolNotifier(showConfirm);
  ValueNotifier<bool> get showPasswordNotifier => _showPasswordNotifier;
  ValueNotifier<bool> get showConfirmNotifier  => _showConfirmNotifier;

  // ── Actions ───────────────────────────────────────────────────────────────

  void selectRole(String role) => selectedRole.value = role;

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1500)); // Phase 5: FirebaseAuth.signIn
    isLoading.value = false;
    _navigateByRole();
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1500)); // Phase 5: FirebaseAuth.createUser
    isLoading.value = false;
    Get.toNamed(AppRoutes.emailVerification, arguments: {'email': emailCtrl.text});
  }

  Future<void> sendPasswordReset() async {
    if (!forgotFormKey.currentState!.validate()) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1200)); // Phase 5: FirebaseAuth.sendPasswordResetEmail
    isLoading.value = false;
    emailSent.value = true;
  }

  Future<void> checkVerification() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1000)); // Phase 5: reload + check emailVerified
    isLoading.value = false;
    _navigateByRole();
  }

  void _navigateByRole() {
    switch (selectedRole.value) {
      case 'owner': Get.offAllNamed(AppRoutes.ownerMain);    break;
      case 'admin': Get.offAllNamed(AppRoutes.adminMain);    break;
      default:      Get.offAllNamed(AppRoutes.customerMain); break;
    }
  }

  void goToRegister()      => Get.toNamed(AppRoutes.register);
  void goToLogin()         => Get.toNamed(AppRoutes.login);
  void goToForgotPassword()=> Get.toNamed(AppRoutes.forgotPassword);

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
