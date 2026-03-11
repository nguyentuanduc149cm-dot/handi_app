import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import 'global_state.dart';
import 'product_model.dart';
import 'product_data.dart';
import 'widgets/welcome_screen.dart';

// --- SHOP PAGE ---
class ShopPage extends StatefulWidget {
  final Function(Product) onAdd;
  final Function(Product) onBuyNow;
  final VoidCallback onOpenCart;
  final List<CartItem> currentCart;
  final int cartCount;

  const ShopPage({
    super.key,
    required this.onAdd,
    required this.onBuyNow,
    required this.onOpenCart,
    required this.currentCart,
    required this.cartCount,
  });

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final filteredProducts = handiProducts.where((p) {
      return p.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HANDI SHOP', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.shopping_cart, size: 28),
                if (widget.cartCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${widget.cartCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: widget.onOpenCart,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            searchQuery = "";
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text("Không tìm thấy sản phẩm!"))
                : GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final p = filteredProducts[index];
                      return Card(
                        elevation: 3,
                        child: Column(
                          children: [
                            Expanded(child: Image.asset(p.image, fit: BoxFit.contain)),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                                  Text(p.price, style: const TextStyle(color: Colors.orange)),
                                  const SizedBox(height: 5),
                                  FittedBox(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.shopping_cart_outlined),
                                          onPressed: () {
                                            widget.onAdd(p);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Đã thêm vào giỏ'), duration: Duration(seconds: 1)),
                                            );
                                          },
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                          onPressed: () => widget.onBuyNow(p),
                                          child: const Text('Mua ngay', style: TextStyle(color: Colors.white)),
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --- CART PAGE ---
class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback onUpdate;

  const CartPage({super.key, required this.cartItems, required this.onUpdate});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Set<CartItem> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    _selectedItems.addAll(widget.cartItems);
  }

  @override
  Widget build(BuildContext context) {
    int totalSelected = _selectedItems.fold(0, (sum, item) => sum + (parsePrice(item.product.price) * item.quantity));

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
                      int lineTotal = parsePrice(item.product.price) * item.quantity;
                      bool isSelected = _selectedItems.contains(item);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          child: Row(
                            children: [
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

// --- CHECKOUT PAGE ---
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
  int _discountAmount = 0;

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
        _discountAmount = 50000;
      } else if (code == "HANDI55") {
        _discountAmount = 55000;
      } else {
        _discountAmount = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    int subTotal = widget.items.fold(0, (sum, item) => sum + (parsePrice(item.product.price) * item.quantity));
    int finalTotal = (subTotal - _discountAmount) < 0 ? 0 : (subTotal - _discountAmount);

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
                            SnackBar(content: Text(_discountAmount > 0 ? "Áp dụng thành công!" : "Mã không hợp lệ!")));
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
                  if (_discountAmount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Giảm giá:'),
                        Text('- ${formatPrice(_discountAmount)}', style: const TextStyle(color: Colors.red)),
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
                        'Đặt hàng thành công!',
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

// --- LIVE PAGE ---
class LivePage extends StatefulWidget {
  const LivePage({super.key});

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HANDI LIVE', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10
        ),
        itemCount: handiProducts.length,
        itemBuilder: (context, index) {
          final p = handiProducts[index];
          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                  builder: (context) => LiveDetailScreen(product: p)
              ));
            },
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(image: AssetImage(p.image), fit: BoxFit.cover),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87]
                    ),
                  ),
                ),
                Positioned(
                  top: 10, left: 10,
                  child: Row(
                    children: [
                      FadeTransition(
                        opacity: _pulseController,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(5)),
                          child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(5)),
                        child: Row(
                          children: [
                            const Icon(Icons.visibility, color: Colors.white, size: 10),
                            const SizedBox(width: 3),
                            Text('${math.Random().nextInt(500) + 100}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Positioned(
                  bottom: 10, left: 10,
                  child: Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class LiveDetailScreen extends StatefulWidget {
  final Product product;
  const LiveDetailScreen({super.key, required this.product});

  @override
  State<LiveDetailScreen> createState() => _LiveDetailScreenState();
}

class _LiveDetailScreenState extends State<LiveDetailScreen> {
  final List<String> _notifs = ["Đức vừa tham gia", "Lan đã thả tim", "Minh đang xem"];
  String _currentNotif = "Chào mừng bạn đến với phiên Live!";
  int _viewerCount = 1250;
  final List<Widget> _hearts = [];

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentNotif = _notifs[math.Random().nextInt(_notifs.length)];
          _viewerCount += math.Random().nextInt(10) - 4;
        });
      }
    });
  }

  void _addHeart() {
    setState(() {
      _hearts.add(const FloatingHeart());
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _hearts.isNotEmpty) {
        setState(() {
          _hearts.removeAt(0);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset(widget.product.image, fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: Colors.black38)),
          ..._hearts,
          Positioned(
            top: 50, right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            top: 50, left: 20,
            child: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white, radius: 18, child: Icon(Icons.person, size: 20)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('HANDI LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text('$_viewerCount người xem', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 230, left: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Container(
                key: ValueKey(_currentNotif),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                child: Text(_currentNotif, style: const TextStyle(color: Colors.yellowAccent, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          Positioned(
            bottom: 110, left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildComment("Người dùng A", "Sản phẩm đẹp quá!"),
                _buildComment("Người dùng B", "Còn size L không shop?"),
                _buildComment("Admin", "Dạ còn ạ, bạn nhấn vào giỏ hàng nhé!"),
              ],
            ),
          ),
          Positioned(
            bottom: 30, left: 15, right: 15,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showQuickBuy(context, widget.product),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.shopping_bag, color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(25)),
                    child: const Center(
                      child: TextField(
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                            hintText: 'Nhắn gì đó...',
                            hintStyle: TextStyle(color: Colors.white70),
                            border: InputBorder.none
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                GestureDetector(
                  onTap: _addHeart,
                  child: const Icon(Icons.favorite, color: Colors.red, size: 40),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildComment(String name, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(10)),
      child: Text('$name: $text', style: const TextStyle(color: Colors.white, fontSize: 13)),
    );
  }

  void _showQuickBuy(BuildContext context, Product p) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 200,
        child: Row(
          children: [
            Image.asset(p.image, width: 100),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(p.price, style: const TextStyle(color: Colors.red, fontSize: 16)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CHỐT ĐƠN NGAY', style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class FloatingHeart extends StatefulWidget {
  const FloatingHeart({super.key});
  @override
  State<FloatingHeart> createState() => _FloatingHeartState();
}

class _FloatingHeartState extends State<FloatingHeart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double _randomX;

  @override
  void initState() {
    super.initState();
    _randomX = math.Random().nextDouble() * 100 + 250;
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          bottom: 30 + (_controller.value * 400),
          left: _randomX + (math.sin(_controller.value * 10) * 20),
          child: Opacity(
            opacity: 1 - _controller.value,
            child: Icon(Icons.favorite, color: Colors.primaries[math.Random().nextInt(Colors.primaries.length)], size: 30),
          ),
        );
      },
    );
  }
}

// --- SALE PAGE ---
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
                  SnackBar(content: Text('Đã hủy và hoàn trả voucher $code')),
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

// --- NOTIFICATION PAGE ---
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  Widget build(BuildContext context) {
    int unreadCount = unreadNotificationsCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // THANH "ĐỌC TẤT CẢ" KIỂU SHOPEE
          if (globalNotifications.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFFF8F8F8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Cập nhật Handi', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  InkWell(
                    onTap: () {
                      setState(() {
                        markAllNotificationsAsRead();
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã đánh dấu tất cả là đã đọc')),
                      );
                    },
                    child: Text(
                      'Đọc tất cả${unreadCount > 0 ? "($unreadCount)" : ""}',
                      style: const TextStyle(
                        color: Color(0xFFEE4D2D), // Màu đỏ cam Shopee
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          // DANH SÁCH THÔNG BÁO
          Expanded(
            child: globalNotifications.isEmpty
                ? const Center(child: Text("Chưa có thông báo nào."))
                : ListView.builder(
                    itemCount: globalNotifications.length,
                    itemBuilder: (context, index) {
                      final item = globalNotifications[index];
                      return ListTile(
                        tileColor: item.isRead ? Colors.transparent : const Color(0xFFFFF5F1),
                        leading: CircleAvatar(
                          backgroundColor: item.isRead ? Colors.grey[300] : const Color(0xFFEE4D2D),
                          child: const Icon(Icons.notifications, color: Colors.white, size: 18),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.body,
                              style: TextStyle(
                                color: item.isRead ? Colors.grey : Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${item.time.day.toString().padLeft(2, '0')}-${item.time.month.toString().padLeft(2, '0')}-${item.time.year} ${item.time.hour}:${item.time.minute.toString().padLeft(2, '0')}",
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                        onTap: () {
                          setState(() {
                            item.isRead = true;
                          });
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --- PROFILE PAGE ---
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Đăng xuất", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Bạn có chắc chắn muốn thoát tài khoản không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("HỦY", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                handiBalance = 10000000;
                waitingConfirmCount = 0;
                lastOrderAmount = 0;
                globalNotifications.clear();
              });

              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đăng xuất!')));

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HandiWelcomeScreen()),
                (route) => false,
              );
            },
            child: const Text("ĐĂNG XUẤT", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showHandiWalletDetail() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        decoration:
            const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),
            const Text("SỐ DƯ VÍ HANDI",
                style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(formatPrice(handiBalance),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionItem(Icons.add_to_photos_outlined, "Nạp tiền", Colors.green),
                _buildActionItem(Icons.file_upload_outlined, "Rút tiền", Colors.orange),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.account_balance, color: Colors.blue),
                  SizedBox(width: 15),
                  Text("Ngân hàng liên kết"),
                  Spacer(),
                  Text("MB BANK", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetails(String label) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 300,
        child: Column(
          children: [
            Text(label.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(),
            const SizedBox(height: 20),
            (label == 'Chờ xác nhận' && waitingConfirmCount > 0)
                ? ListTile(
                    leading: const Icon(Icons.shopping_bag, color: Colors.orange),
                    title: const Text("Đơn hàng chưa xác nhận"),
                    subtitle: Text("Giá trị hoàn trả: ${formatPrice(lastOrderAmount)}"),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () {
                        setState(() {
                          addNotification("Hoàn tiền", "Đã hoàn trả ${formatPrice(lastOrderAmount)} vào ví của bạn.");
                          handiBalance = handiBalance + lastOrderAmount;
                          waitingConfirmCount = waitingConfirmCount - 1;
                          lastOrderAmount = 0;
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Đã hủy đơn & Hoàn trả tiền vào ví!'),
                          backgroundColor: Colors.green,
                        ));
                      },
                      child: const Text("HỦY ĐƠN", style: TextStyle(color: Colors.white)),
                    ),
                  )
                : const Expanded(child: Center(child: Text("Không có đơn hàng nào."))),
          ],
        ),
      ),
    );
  }

  void _showUpdateInfoSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CẬP NHẬT THÔNG TIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const TextField(decoration: InputDecoration(labelText: 'Họ và Tên', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            const TextField(decoration: InputDecoration(labelText: 'Số điện thoại', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
            const SizedBox(height: 15),
            const TextField(decoration: InputDecoration(labelText: 'Địa chỉ nhận hàng', border: OutlineInputBorder()), maxLines: 2),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã cập nhật thông tin thành công!'), backgroundColor: Colors.green),
                );
              },
              child: const Text('LƯU THÔNG TIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('HỒ SƠ CỦA TÔI', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildUserInfo(),
            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _showHandiWalletDetail,
                      child: _buildWallet(Icons.account_balance_wallet, 'Ví HANDI', formatPrice(handiBalance)),
                    ),
                  ),
                  Container(width: 1, height: 30, color: Colors.grey[200]),
                  Expanded(child: _buildWallet(Icons.credit_card, 'Ví HALATER', '2.000.000đ')),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Đơn hàng của tôi', style: TextStyle(fontWeight: FontWeight.bold)),
                      InkWell(
                        onTap: () => _showOrderDetails('Lịch sử đơn hàng'),
                        child: const Text('Xem lịch sử >', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildOrderStep(Icons.receipt_long, 'Chờ xác nhận', waitingConfirmCount),
                      _buildOrderStep(Icons.inventory_2, 'Chờ lấy hàng', 0),
                      _buildOrderStep(Icons.local_shipping, 'Đang giao', 0),
                      _buildOrderStep(Icons.check_circle, 'Đã giao', 0),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  _buildMenuItem(Icons.person_outline, 'Cập nhật thông tin cá nhân', onTap: _showUpdateInfoSheet),
                  _buildMenuItem(Icons.location_on_outlined, 'Địa chỉ nhận hàng'),
                  _buildMenuItem(Icons.shield_outlined, 'Bảo mật tài khoản'),
                  _buildMenuItem(Icons.help_outline, 'Trung tâm trợ giúp'),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  _buildMenuItem(Icons.logout, 'Đăng xuất', isLogout: true, onTap: _showLogoutDialog),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFEEEEEE),
              backgroundImage: AssetImage('assets/photoo/avatar.png'),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Nguyễn Tuấn Đức',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Thành viên Đồng',
                    style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_note, color: Colors.blue, size: 30),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildWallet(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildOrderStep(IconData icon, String label, int count) {
    return InkWell(
      onTap: () => _showOrderDetails(label),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: Colors.grey[600], size: 28),
                if (count > 0)
                  Positioned(
                    right: -8,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text('$count',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isLogout = false, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : Colors.black),
      title: Text(title,
          style: TextStyle(
              fontSize: 14,
              color: isLogout ? Colors.red : Colors.black,
              fontWeight: isLogout ? FontWeight.bold : FontWeight.normal)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap ?? () {},
    );
  }
}
