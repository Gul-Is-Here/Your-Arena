import 'package:get/get.dart';
import 'package:your_arena/features/admin/presentation/controllers/admin_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_arena_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IArenaRepository>(() => FirebaseArenaRepository(), fenix: true);
    Get.lazyPut<AdminController>(() => AdminController(), fenix: true);
  }
}
