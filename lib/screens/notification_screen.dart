import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    // ข้อมูลจำลองการแจ้งเตือน
    final List<Map<String, dynamic>> notifications = [
      {'title': 'พัสดุของคุณกำลังจัดส่ง 📦', 'subtitle': 'พัสดุหมายเลข TH1234567890STB อยู่ระหว่างการนำจ่ายให้ลูกค้า', 'time': '10 นาทีที่แล้ว', 'icon': Icons.local_shipping, 'color': Colors.blue},
      {'title': 'รับฟรี 50 แต้ม! 🎉', 'subtitle': 'อย่าลืมทำภารกิจรีวิวสินค้าเพื่อรับแต้มพิเศษสำหรับแลกของรางวัล', 'time': '2 ชั่วโมงที่แล้ว', 'icon': Icons.stars, 'color': Colors.amber},
      {'title': 'โปรโมชั่นพิเศษสำหรับคุณ 🌟', 'subtitle': 'ลด 10% สำหรับกล่องสุ่ม Mystery Box พรีเมียมประจำเดือน', 'time': '1 วันที่แล้ว', 'icon': Icons.local_offer, 'color': Colors.redAccent},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('การแจ้งเตือน', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: notifications.isEmpty
          ? Center(child: Text('ไม่มีการแจ้งเตือนใหม่', style: TextStyle(color: Colors.grey.shade500)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final noti = notifications[index];
                return Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: noti['color'].withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(noti['icon'], color: noti['color']),
                    ),
                    title: Text(noti['title'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(noti['subtitle'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 8),
                          Text(noti['time'], style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}