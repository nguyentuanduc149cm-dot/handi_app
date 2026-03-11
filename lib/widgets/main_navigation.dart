import 'package:flutter/material.dart';
import '../product_model.dart';
import '../app_pages.dart';
import '../global_state.dart'; 

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  List<CartItem> cart = [];

  void _addToCart(Product p) {
    setState(() {
      int index = cart.indexWhere((item) => item.product.name == p.name);
      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(product: p));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      ShopPage(
        cartCount: cart.fold(0, (int sum, item) => sum + item.quantity),
        currentCart: cart,
        onAdd: _addToCart,
        onBuyNow: (p) => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CheckoutPage(items: [CartItem(product: p)]),
          ),
        ),
        onOpenCart: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CartPage(
                cartItems: cart,
                onUpdate: () => setState(() {}),
              ),
            ),
          );
          setState(() {});
        },
      ),
      const LivePage(),
      const SalePage(),
      const NotificationPage(),
      const ProfilePage(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey,
          onTap: (i) {
            setState(() {
              _currentIndex = i;
            });
          },
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Shop'),
            const BottomNavigationBarItem(icon: Icon(Icons.live_tv_outlined), label: 'Live'),
            const BottomNavigationBarItem(icon: Icon(Icons.flash_on_outlined), label: 'Sale'),
            
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_outlined),
                  if (unreadNotificationsCount > 0)
                    Positioned(
                      right: -5,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '$unreadNotificationsCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Thông báo',
            ),
            
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Cá nhân'),
          ],
        ),
      ),
    );
  }
}
