import '../models/notification.dart';

// Biến trạng thái toàn cục
int handiBalance = 10000000;
int waitingConfirmCount = 0;
int lastOrderAmount = 0;
int currentDiscount = 0;
String appliedCode = "";

List<HandiNotification> globalNotifications = [];

Map<String, int> voucherStock = {
  "HANDI50": 2,
  "HANDI55": 2,
};

// Hàm tiện ích
void addNotification(String title, String body) {
  globalNotifications.insert(0, HandiNotification(
    title: title,
    body: body,
    time: DateTime.now(),
  ));
}

String formatPrice(int price) {
  String p = price.toString();
  RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return p.replaceAllMapped(reg, (Match match) => '${match[1]}.') + " đ";
}

int parsePrice(String price) {
  return int.parse(price.replaceAll(RegExp(r'[^0-9]'), ''));
}
