import 'package:get/get.dart';
import 'package:your_arena/features/customer/home/presentation/controllers/home_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_arena_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IArenaRepository>(() => FirebaseArenaRepository(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  }
}
