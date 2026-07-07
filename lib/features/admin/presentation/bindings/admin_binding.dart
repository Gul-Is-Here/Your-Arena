import 'package:get/get.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_arena_repository.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_featured_repository.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_user_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_featured_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_user_repository.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IArenaRepository>(() => FirebaseArenaRepository(), fenix: true);
    Get.lazyPut<IUserRepository>(() => FirebaseUserRepository(), fenix: true);
    Get.lazyPut<IFeaturedRepository>(() => FirebaseFeaturedRepository(), fenix: true);
    Get.lazyPut<AdminController>(() => AdminController(), fenix: true);
  }
}
