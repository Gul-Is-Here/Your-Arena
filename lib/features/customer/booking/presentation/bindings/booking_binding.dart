import 'package:get/get.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';
import 'package:your_arena/shared/repositories/firebase/firebase_booking_repository.dart';
import 'package:your_arena/shared/repositories/interfaces/i_booking_repository.dart';

class BookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IBookingRepository>(
        () => FirebaseBookingRepository(), fenix: true);
    Get.lazyPut<BookingController>(() => BookingController(), fenix: true);
  }
}
