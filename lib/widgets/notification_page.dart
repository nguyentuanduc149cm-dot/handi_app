import 'package:flutter/material.dart';
import '../global_state.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('THÔNG BÁO', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: globalNotifications.isEmpty
          ? const Center(child: Text("Chưa có thông báo nào."))
          : ListView.builder(
              itemCount: globalNotifications.length,
              itemBuilder: (context, index) {
                final item = globalNotifications[index];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Icon(Icons.notifications, color: Colors.white, size: 18),
                  ),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(item.body),
                  trailing: Text(
                    "${item.time.hour}:${item.time.minute.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                );
              },
            ),
    );
  }
}
