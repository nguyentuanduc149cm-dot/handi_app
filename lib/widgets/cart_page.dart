import 'package:flutter/material.dart';
import '../global_state.dart'; // Sử dụng model và state từ đây
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback onUpdate;

  const CartPage({super.key, required this.cartItems, required this.onUpdate});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  // Tập hợp lưu trữ các item được chọn
  final Set<CartItem> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    // Mặc định chọn tất cả khi mới vào trang
    _selectedItems.addAll(widget.cartItems);
  }

  @override
  Widget build(BuildContext context) {
    // Tính tổng tiền chỉ cho những mặt hàng được chọn
    // Ép kiểu sang int để tránh lỗi 'num'
    int totalSelected = _selectedItems.fold(0, (int sum, item) => sum + (parsePrice(item.product.price) * item.quantity).toInt());

    return Scaffold(
      appBar: AppBar(
        title: const Text('GIỎ HÀNG CỦA TÔI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
        actions: [
          if (widget.cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Row(
                children: [
                  const Text('Tất cả', style: TextStyle(color: Colors.black, fontSize: 12)),
                  Checkbox(
                    value: _selectedItems.length == widget.cartItems.length && widget.cartItems.isNotEmpty,
                    activeColor: Colors.black,
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedItems.clear();
                          _selectedItems.addAll(widget.cartItems);
                        } else {
                          _selectedItems.clear();
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
      body: widget.cartItems.isEmpty
          ? const Center(child: Text('Giỏ hàng đang trống!'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      // Ép kiểu lineTotal sang int
                      int lineTotal = (parsePrice(item.product.price) * item.quantity).toInt();
                      bool isSelected = _selectedItems.contains(item);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          child: Row(
                            children: [
                              // Ô dấu tích
                              Checkbox(
                                value: isSelected,
                                activeColor: Colors.black,
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedItems.add(item);
                                    } else {
                                      _selectedItems.remove(item);
                                    }
                                  });
                                },
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(item.product.image, width: 60, height: 60, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    const SizedBox(height: 5),
                                    Text(formatPrice(lineTotal),
                                        style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedItems.remove(item);
                                        widget.cartItems.removeAt(index);
                                      });
                                      widget.onUpdate();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text('Đã xóa ${item.product.name} khỏi giỏ hàng'),
                                            duration: const Duration(seconds: 1)),
                                      );
                                    },
                                    child: Icon(Icons.delete_outline, color: Colors.red[400], size: 22),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove, size: 14),
                                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                          onPressed: () => setState(() {
                                            if (item.quantity > 1) {
                                              item.quantity--;
                                              widget.onUpdate();
                                            }
                                          }),
                                        ),
                                        Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        IconButton(
                                          icon: const Icon(Icons.add, size: 14),
                                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                          onPressed: () => setState(() {
                                            item.quantity++;
                                            widget.onUpdate();
                                          }),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Đã chọn (${_selectedItems.length}):', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                          Text(formatPrice(totalSelected),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedItems.isEmpty ? Colors.grey : Colors.black,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _selectedItems.isEmpty
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CheckoutPage(
                                      items: _selectedItems.toList(),
                                      onBookingSuccess: () {
                                        setState(() {
                                          // Xóa những item đã thanh toán khỏi giỏ hàng
                                          widget.cartItems.removeWhere((element) => _selectedItems.contains(element));
                                          _selectedItems.clear();
                                        });
                                        widget.onUpdate();
                                      },
                                    ),
                                  ),
                                );
                              },
                        child: const Text('THANH TOÁN NGAY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
