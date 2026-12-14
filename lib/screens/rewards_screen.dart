import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/translations.dart';

class RewardsScreen extends StatelessWidget {
  final int points;
  final bool isCheckInDone;
  final bool isReviewDone;
  final Function(int, String) onDoTask;
  final Function(int, String) onRedeem; // ตัวรับคำสั่งกดแลกรางวัล

  const RewardsScreen({
    super.key, 
    required this.points, 
    required this.isCheckInDone, 
    required this.isReviewDone, 
    required this.onDoTask,
    required this.onRedeem, // บังคับให้รับค่าจาก main.dart
  });

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;
    
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF2F4EC);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F7),
      appBar: AppBar(
        title: Text(T.get('rewards_title', lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), 
        centerTitle: true, 
        backgroundColor: Colors.transparent
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- แบนเนอร์ด้านบน ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.black, 
                borderRadius: BorderRadius.circular(20),
                border: isDark ? Border.all(color: Colors.grey.shade800) : null
              ),
              child: Row(
                children: [
                  const Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(T.get('trending_desc', lang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, height: 1.3))
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // --- กล่องโชว์คะแนนสะสม ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(T.get('my_points', lang), style: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('$points', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF4A6B22))),
                    ],
                  ),
                  const Icon(Icons.stars, color: Colors.amber, size: 50),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // --- ภารกิจประจำวัน ---
            Text(T.get('daily_missions', lang), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 8),
            _buildMissionRow(
              isDark, 
              T.get('mission_checkin', lang), 
              T.get('mission_checkin_pts', lang), 
              T.get('mission_success', lang),
              isCheckInDone, 
              () => onDoTask(10, 'checkin')
            ),
            _buildMissionRow(
              isDark, 
              T.get('mission_review', lang), 
              T.get('mission_review_pts', lang), 
              T.get('mission_success', lang),
              isReviewDone, 
              () => onDoTask(50, 'review')
            ),
            const SizedBox(height: 24),
            
            // --- ของรางวัลแนะนำ (กดได้แล้ว!) ---
            Text(T.get('recommended_rewards', lang), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildGiftCard(context, isDark, lang, 'ส่งฟรี 1 ครั้ง', T.get('reward_free_shipping', lang), 400),
                const SizedBox(width: 8),
                _buildGiftCard(context, isDark, lang, 'ส่วนลด 50 บาท', T.get('reward_discount_50', lang), 600),
                const SizedBox(width: 8),
                _buildGiftCard(context, isDark, lang, 'Mystery Snack', T.get('reward_mystery_snack', lang), 800),
              ],
            )
          ],
        ),
      ),
    );
  }

  // --- Widget สร้างปุ่มภารกิจ ---
  Widget _buildMissionRow(bool isDark, String title, String pts, String successLabel, bool checked, VoidCallback onTap) {
    return Card(
      elevation: 0,
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), 
        side: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200)
      ),
      child: ListTile(
        leading: Icon(checked ? Icons.check_circle : Icons.circle_outlined, color: checked ? Colors.green : Colors.grey),
        title: Text(title, style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Colors.black87, decoration: checked ? TextDecoration.lineThrough : null)),
        trailing: ElevatedButton(
          onPressed: checked ? null : onTap,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B22), foregroundColor: Colors.white, disabledBackgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade300, elevation: 0),
          child: Text(checked ? successLabel : pts, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // --- Widget สร้างปุ่มของรางวัล (เปลี่ยนให้กดได้) ---
  Widget _buildGiftCard(BuildContext context, bool isDark, String lang, String rawText, String localizedText, int cost) {
    bool canRedeem = points >= cost; // เช็คว่าแต้มพอไหม

    return Expanded(
      child: InkWell(
        onTap: () {
          if (canRedeem) {
            onRedeem(cost, rawText); // สั่งหักแต้ม
          } else {
            // เด้งแจ้งเตือนถ้าแต้มไม่พอ
            String localizedMsg = T.get('reward_insufficient_pts', lang)
                .replaceAll('{name}', localizedText)
                .replaceAll('{pts}', (cost - points).toString());
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedMsg)));
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: canRedeem 
                ? (isDark ? const Color(0xFF1E1E1E) : Colors.white) 
                : (isDark ? Colors.black26 : Colors.grey.shade100), // สีหม่นลงถ้าแต้มไม่พอ
            borderRadius: BorderRadius.circular(14), 
            border: Border.all(
              color: canRedeem ? const Color(0xFF4A6B22) : (isDark ? Colors.grey.shade800 : Colors.grey.shade300), 
              width: canRedeem ? 1.5 : 1
            )
          ),
          child: Column(
            children: [
              Icon(Icons.card_giftcard, color: canRedeem ? Colors.redAccent : Colors.grey, size: 28),
              const SizedBox(height: 8),
              Text(localizedText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: canRedeem ? (isDark ? Colors.white : Colors.black) : Colors.grey), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('$cost ${T.get('reward_pts_suffix', lang)}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}