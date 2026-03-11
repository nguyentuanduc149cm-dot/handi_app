import 'package:flutter/material.dart';
import 'product_model.dart';

// --- MODELS (ĐỊNH NGHĨA DUY NHẤT TẠI ĐÂY) ---
class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
}

class HandiNotification {
  final String title;
  final String body;
  final DateTime time;
  bool isRead;

  HandiNotification({
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });
}

// --- GLOBAL STATE ---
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

// --- FUNCTIONS ---
void addNotification(String title, String body) {
  globalNotifications.insert(0, HandiNotification(
    title: title,
    body: body,
    time: DateTime.now(),
  ));
}

void markAllNotificationsAsRead() {
  for (var notif in globalNotifications) {
    notif.isRead = true;
  }
}

int get unreadNotificationsCount {
  return globalNotifications.where((notif) => !notif.isRead).length;
}

String formatPrice(int price) {
  String p = price.toString();
  RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return p.replaceAllMapped(reg, (Match match) => '${match[1]}.') + " đ";
}

int parsePrice(String price) {
  String cleanPrice = price.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(cleanPrice) ?? 0;
}
