import 'package:flutter/material.dart';
import '../product_model.dart';
import '../product_data.dart';
import '../models.dart';
import '../global_state.dart';
import 'checkout_page.dart';

class SalePage extends StatefulWidget {
  const SalePage({super.key});

  @override
  State<SalePage> createState() => SalePageState();
}

class SalePageState extends State<SalePage> {
  void _applyVoucher(String code, int discountValue) {
    if (appliedCode == code) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mã này đang được áp dụng rồi!')),
      );
      return;
    }

    if (appliedCode.isNotEmpty && appliedCode != code) {
      voucherStock[appliedCode] = (voucherStock[appliedCode] ?? 0) + 1;
    }

    if (voucherStock[code]! > 0) {
      setState(() {
        currentDiscount = discountValue;
        appliedCode = code;
        voucherStock[code] = voucherStock[code]! - 1;
        addNotification("Voucher", "Bạn đã nhận mã giảm giá $code thành công.");
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã áp dụng mã $code. (Còn lại ${voucherStock[code]} lượt)'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mã $code đã hết lượt!'), backgroundColor: Colors.red),
      );
    }
  }

  void _showVoucherDialog(BuildContext context, String code, String discount, int discountValue) {
    bool isApplied = appliedCode == code;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("MÃ GIẢM GIÁ", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Giảm $discount cho dòng sản phẩm này", textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border.all(color: Colors.black26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(code, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (isApplied) {
                setState(() {
                  voucherStock[code] = (voucherStock[code] ?? 0) + 1;
                  appliedCode = "";
                  currentDiscount = 0;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã hủy và hoàn trả 1 lượt cho mã $code')),
                );
              }
              Navigator.pop(context);
            },
            child: Text(
              isApplied ? "HỦY ÁP DỤNG" : "QUAY LẠI",
              style: TextStyle(
                color: isApplied ? Colors.red : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (!isApplied)
            ElevatedButton(
              onPressed: () {
                if (appliedCode.isNotEmpty && appliedCode != code) {
                  setState(() {
                    voucherStock[appliedCode] = (voucherStock[appliedCode] ?? 0) + 1;
                  });
                }
                Navigator.pop(context);
                _applyVoucher(code, discountValue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("LẤY MÃ", style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('FLASH SALE 02.02', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("MÃ GIẢM GIÁ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[700])),
                  const SizedBox(height: 10),
                  _buildVoucherCard(context, "VOUCHER", "GIẢM 50K", "HANDI50", 50),
                  _buildVoucherCard(context, "VOUCHER", "GIẢM 55K", "HANDI55", 55),
                ],
              ),
            ),
            if (appliedCode.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(10),
                color: Colors.orange[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 18),
                    const SizedBox(width: 8),
                    Text("Đang áp dụng mã: $appliedCode (-${currentDiscount}k)",
                        style: TextStyle(color: Colors.orange[900], fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.flash_on, color: Colors.orange),
                  SizedBox(width: 5),
                  Text("SẢN PHẨM ĐANG SALE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: handiProducts.length,
              itemBuilder: (context, index) {
                return _buildSaleItem(handiProducts[index]);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherCard(BuildContext context, String title, String discount, String code, int val) {
    bool isApplied = appliedCode == code;
    int stock = voucherStock[code] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: isApplied ? Colors.orange : Colors.black12, width: isApplied ? 2 : 1),
        borderRadius: BorderRadius.circular(10),
        color: stock == 0 ? Colors.grey[50] : (isApplied ? Colors.orange.withValues(alpha: 0.05) : Colors.white),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: stock == 0 ? Colors.grey : Colors.black)),
              Text("$discount - Còn lại: $stock",
                  style: TextStyle(color: stock == 0 ? Colors.grey : Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              if (isApplied) {
                setState(() {
                  voucherStock[code] = (voucherStock[code] ?? 0) + 1;
                  appliedCode = "";
                  currentDiscount = 0;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đã hủy và hoàn trả voucher $code')),
                );
              } else if (stock > 0) {
                _showVoucherDialog(context, code, discount, val);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: stock == 0 && !isApplied ? Colors.grey : (isApplied ? Colors.red : Colors.black),
            ),
            child: Text(isApplied ? "HỦY" : (stock == 0 ? "HẾT MÃ" : "LẤY MÃ"),
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildSaleItem(Product p) {
    int originalPrice = parsePrice(p.price);
    int newPrice = originalPrice - (currentDiscount * 1000);
    if (newPrice < 0) newPrice = 0;

    String formattedNewPrice = formatPrice(newPrice);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(p.image, width: 80, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (currentDiscount > 0)
                  Text(p.price,
                      style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough, fontSize: 12)),
                Text(formattedNewPrice,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutPage(
                    items: [
                      CartItem(
                        product: Product(id: p.id, name: p.name, price: formattedNewPrice, image: p.image),
                      )
                    ],
                    appliedVoucherCode: appliedCode,
                    onBookingSuccess: () {
                      setState(() {
                        appliedCode = "";
                        currentDiscount = 0;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đặt hàng thành công!'),
                          backgroundColor: Colors.black,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentDiscount > 0 ? Colors.red : Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text("MUA LIỀN", style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
