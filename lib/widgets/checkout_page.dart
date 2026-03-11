import 'package:flutter/material.dart';
import '../models.dart';
import '../global_state.dart';
import 'welcome_screen.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItem> items;
  final String? appliedVoucherCode;
  final VoidCallback? onBookingSuccess;

  const CheckoutPage({super.key, required this.items, this.appliedVoucherCode, this.onBookingSuccess});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

enum PaymentMethod { cod, bank, card }

class _CheckoutPageState extends State<CheckoutPage> {
  PaymentMethod? _paymentMethod = PaymentMethod.cod;
  late TextEditingController _voucherController;
  int discountAmount = 0;

  @override
  void initState() {
    super.initState();
    _voucherController = TextEditingController(text: widget.appliedVoucherCode ?? "");
    _updateDiscount(widget.appliedVoucherCode ?? "");
  }

  void _updateDiscount(String code) {
    code = code.trim().toUpperCase();
    setState(() {
      if (code == "HANDI50") {
        discountAmount = 50000;
      } else if (code == "HANDI55") {
        discountAmount = 55000;
      } else {
        discountAmount = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    int subTotal = widget.items.fold(0, (sum, item) => sum + (parsePrice(item.product.price) * item.quantity));
    int finalTotal = (subTotal - discountAmount) < 0 ? 0 : (subTotal - discountAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('THANH TOÁN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Địa chỉ nhận hàng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Card(
                child: ListTile(
                    leading: Icon(Icons.location_on_outlined, color: Colors.blue),
                    title: Text('Nguyễn Văn A - 0987654321'),
                    subtitle: Text('123 Đường ABC, Phường X, Quận Y, TP.HCM'),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16))),
            const SizedBox(height: 20),
            const Text('Sản phẩm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: widget.items.map((item) {
                  return ListTile(
                    leading: Image.asset(item.product.image, width: 50),
                    title: Text(item.product.name),
                    subtitle: Text(item.product.price),
                    trailing: Text('x ${item.quantity}'),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                child: Row(children: [
                  const Icon(Icons.discount_outlined, color: Colors.green),
                  const SizedBox(width: 16),
                  Expanded(
                      child: TextField(
                          controller: _voucherController,
                          decoration: const InputDecoration(hintText: 'Nhập mã giảm giá', border: InputBorder.none))),
                  TextButton(
                      onPressed: () {
                        _updateDiscount(_voucherController.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(discountAmount > 0 ? "Áp dụng thành công!" : "Mã không hợp lệ!")));
                      },
                      child: const Text('Áp dụng', style: TextStyle(fontWeight: FontWeight.bold)))
                ]),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Phương thức thanh toán', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  RadioListTile<PaymentMethod>(
                      title: const Text('Thanh toán khi nhận hàng'),
                      value: PaymentMethod.cod,
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  RadioListTile<PaymentMethod>(
                      title: const Text('Chuyển khoản ngân hàng'),
                      value: PaymentMethod.bank,
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  RadioListTile<PaymentMethod>(
                      title: const Text('Thẻ/Ví điện tử'),
                      value: PaymentMethod.card,
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Tạm tính:'),
                    Text(formatPrice(subTotal)),
                  ]),
                  if (discountAmount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Giảm giá:'),
                        Text('- ${formatPrice(discountAmount)}', style: const TextStyle(color: Colors.red)),
                      ]),
                    ),
                  const Divider(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Tổng cộng:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(formatPrice(finalTotal),
                        style: const TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          onPressed: () {
            setState(() {
              lastOrderAmount = finalTotal;
              waitingConfirmCount++;
              handiBalance = handiBalance - finalTotal;
              widget.items.clear();
            });

            addNotification("Đơn hàng mới", "Bạn đã đặt đơn hàng trị giá ${formatPrice(finalTotal)} thành công.");

            if (widget.onBookingSuccess != null) {
              widget.onBookingSuccess!();
            }

            Navigator.of(context).pop();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Đặt hàng thành công! Giỏ hàng đã được làm trống.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                margin: EdgeInsets.all(10),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: const Text('ĐẶT HÀNG', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
