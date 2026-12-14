import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/translations.dart';
import 'qr_scanner_screen.dart';

class MyBoxScreen extends StatelessWidget {
  final List<Map<String, dynamic>> history; 

  const MyBoxScreen({super.key, required this.history});

  String getLocalizedProductName(String name, String lang) {
    if (name == 'อกไก่แผ่นอบกรอบลีน') return T.get('prod_chicken_chips', lang);
    if (name == 'กราโนล่าเบอร์รี่คลีน 0%') return T.get('prod_granola', lang);
    if (name == 'นมอัลมอนด์คีโตสูตรจืด') return T.get('prod_almond_milk', lang);
    if (name == 'เจลลี่บุกสไตล์เกาหลี (ฮิต)') return T.get('prod_jelly', lang);
    if (name == 'ชาหมักคอมบูชาสปาร์คกลิ้ง') return T.get('prod_kombucha', lang);
    if (name == 'มันหนึบเบนิฮารุกะคลีน') return T.get('prod_sweet_potato', lang);
    if (name == 'กล้วยน้ำว้าอบพลังงานแสงอาทิตย์') return T.get('prod_banana', lang);
    if (name == 'ถั่วรวมอบเกลือโซเดียมต่ำ') return T.get('prod_nuts', lang);
    if (name == 'ฟักทองอบกรอบแคลต่ำ') return T.get('prod_pumpkin', lang);
    if (name == 'กล่องสุ่ม SnackTrend Mini') return T.get('prod_mystery_mini', lang);
    if (name == 'Mystery Box พรีเมียมประจำเดือน') return T.get('prod_mystery_premium', lang);
    return T.get(name, lang);
  }

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;
    
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    bool hasOrder = history.isNotEmpty;
    Map<String, dynamic>? latestOrder = hasOrder ? history.last : null;
    
    String trackingNo = "";
    List<dynamic> itemsInBox = [];
    if (hasOrder && latestOrder != null) {
      String dateStr = latestOrder['date'].toString().replaceAll(RegExp(r'[^0-9]'), '');
      trackingNo = 'TH${dateStr}STB';
      itemsInBox = latestOrder['items'];
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F7),
      appBar: AppBar(
        title: Text(T.get('box_title', lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: !hasOrder
          ? Center(child: Text(T.get('no_orders', lang), style: const TextStyle(color: Colors.grey)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor, 
                      borderRadius: BorderRadius.circular(16), 
                      boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(T.get('tracking_no', lang), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), 
                              decoration: BoxDecoration(color: isDark ? const Color(0xFF2D3C1B) : Colors.green.shade50, borderRadius: BorderRadius.circular(8)), 
                              child: Text(T.get('shipping_status', lang), style: TextStyle(color: isDark ? const Color(0xFF7FA851) : Colors.green.shade700, fontSize: 10, fontWeight: FontWeight.bold))
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(trackingNo, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: textColor)),
                        const Divider(height: 20),
                        Text(T.get('items_in_box', lang), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: textColor)),
                        const SizedBox(height: 8),
                        ...itemsInBox.map((item) {
                          final prodName = getLocalizedProductName(item['name'], lang);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('• $prodName', style: TextStyle(fontSize: 13, color: isDark ? Colors.grey.shade300 : Colors.black87)),
                                Text('x${item['quantity']}', style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10), 
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF2D3C1B) : const Color(0xFFEDF1DC), 
                                shape: BoxShape.circle
                              ), 
                              child: const Icon(Icons.storefront, color: Color(0xFF4A6B22), size: 20)
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(T.get('sender', lang), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                                Text(T.get('warehouse', lang), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(T.get('latest_status', lang), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 16),
                  _buildTimelineStep(isDark, T.get('status_order_success', lang), latestOrder!['date'], true, true),
                  _buildTimelineStep(isDark, T.get('status_preparing', lang), T.get('warehouse', lang), true, true),
                  _buildTimelineStep(isDark, T.get('status_shipping', lang), T.get('status_in_delivery_detail', lang), true, false),
                  _buildTimelineStep(isDark, T.get('status_delivered', lang), T.get('status_waiting_sign', lang), false, false),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity, height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QRScannerScreen()),
                        );
                      },
                      icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                      label: Text(T.get('scan_review_btn', lang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      style: ElevatedButton.styleFrom(backgroundColor: isDark ? const Color(0xFF4A6B22) : Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    ),
                  )
                ],
              ),
            ),
    );
  }


  Widget _buildTimelineStep(bool isDark, String title, String subtitle, bool isDone, bool isLastCurrent) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20, height: 20,
              decoration: BoxDecoration(color: isDone ? const Color(0xFF4A6B22) : Colors.grey.shade300, shape: BoxShape.circle),
              child: isDone ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            if (!isLastCurrent && isDone) Container(width: 2, height: 40, color: const Color(0xFF4A6B22)),
            if (!isLastCurrent && !isDone) Container(width: 2, height: 40, color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: isDone ? FontWeight.bold : FontWeight.normal, color: isDone ? (isDark ? Colors.white : Colors.black) : Colors.grey)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 20),
            ],
          ),
        )
      ],
    );
  }
}