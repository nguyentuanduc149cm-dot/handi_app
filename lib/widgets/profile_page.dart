import 'package:flutter/material.dart';
import '../global_state.dart';
import 'welcome_screen.dart';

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
                  _buildMenuItem(Icons.person_outline, 'Cập nhật thông tin cá nhân'),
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
