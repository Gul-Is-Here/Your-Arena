import 'package:get/get.dart';
import 'package:your_arena/features/customer/booking/presentation/controllers/booking_controller.dart';

class BookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingController>(() => BookingController(), fenix: true);
  }
}
