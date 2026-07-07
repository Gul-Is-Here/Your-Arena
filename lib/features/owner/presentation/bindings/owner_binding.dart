import 'package:get/get.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_controller.dart';
import 'package:your_arena/features/owner/presentation/controllers/owner_chat_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_arena_repository.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_booking_repository.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_featured_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_arena_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_booking_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_featured_repository.dart';

class OwnerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IArenaRepository>(
        () => FirebaseArenaRepository(), fenix: true);
    Get.lazyPut<IBookingRepository>(
        () => FirebaseBookingRepository(), fenix: true);
    Get.lazyPut<IFeaturedRepository>(
        () => FirebaseFeaturedRepository(), fenix: true);
    Get.lazyPut<OwnerController>(() => OwnerController(), fenix: true);
    Get.lazyPut<OwnerChatController>(() => OwnerChatController(), fenix: true);
  }
}
