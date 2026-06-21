import 'package:get/get.dart';
import 'package:your_arena/features/auth/presentation/controllers/auth_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_auth_repository.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_user_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_auth_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_user_repository.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IAuthRepository>(
      () => FirebaseAuthRepository(),
      fenix: true,
    );
    Get.lazyPut<IUserRepository>(
      () => FirebaseUserRepository(),
      fenix: true,
    );
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
  }
}
