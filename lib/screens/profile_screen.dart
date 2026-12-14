import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart';
import '../utils/translations.dart';
import 'login_screen.dart';
import 'settings_screen.dart'; 

class ProfileScreen extends StatelessWidget {
  final String userName; 
  final String plan;
  final int points;
  final List<Map<String, dynamic>> cart;
  final List<Map<String, dynamic>> history;
  final Function(int) onRemove;
  final Function(int) onCheckout;
  final Function(String) onUpdateName; 

  const ProfileScreen({
    super.key, 
    required this.userName,
    required this.plan, 
    required this.points, 
    required this.cart, 
    required this.history, 
    required this.onRemove, 
    required this.onCheckout,
    required this.onUpdateName,
  });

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

    int total = cart.fold(0, (sum, item) => sum + (item['price'] as int) * (item['quantity'] as int));
    final User? user = FirebaseAuth.instance.currentUser;
    final String displayEmail = user?.email ?? '';

    String displayPlan = plan == "ยังไม่ได้สมัครสมาชิก" ? T.get('no_plan', lang) : plan;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: isDark ? Colors.white : Colors.black87),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => SettingsScreen(currentName: userName, onUpdateName: onUpdateName)
              ));
            },
          )
        ],
      ),
      body: Column(
        children: [
          const CircleAvatar(radius: 36, backgroundColor: Colors.amber, child: Icon(Icons.person, size: 40, color: Colors.white)),
          const SizedBox(height: 8),
          Text(userName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
          if (displayEmail.isNotEmpty) Text(displayEmail, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 4),
          Text('${T.get('plan_label', lang)}: $displayPlan | $points ${T.get('pt_label', lang)}', style: const TextStyle(color: Color(0xFF4A6B22), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 16),
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: const Color(0xFF4A6B22), 
                    indicatorColor: const Color(0xFF4A6B22), 
                    unselectedLabelColor: isDark ? Colors.grey : Colors.grey.shade400,
                    tabs: [Tab(text: T.get('tab_cart', lang)), Tab(text: T.get('tab_history', lang))]
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        cart.isEmpty 
                          ? Center(child: Text(T.get('cart_empty', lang), style: const TextStyle(color: Colors.grey))) 
                          : ListView.builder(
                              itemCount: cart.length, 
                              itemBuilder: (context, i) {
                                final prodName = getLocalizedProductName(cart[i]['name'], lang);
                                return ListTile(
                                  title: Text(prodName, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)), 
                                  subtitle: Text('฿${cart[i]['price']} x ${cart[i]['quantity']}', style: const TextStyle(color: Colors.grey)), 
                                  trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => onRemove(i))
                                );
                              }
                            ),
                        history.isEmpty 
                          ? Center(child: Text(T.get('history_empty', lang), style: const TextStyle(color: Colors.grey))) 
                          : ListView.builder(
                              itemCount: history.length, 
                              itemBuilder: (context, i) {
                                final order = history[history.length - 1 - i];
                                final items = order['items'] as List<dynamic>;
                                String displayStatus = order['status'] ?? '';
                                if (displayStatus == 'จัดเตรียมสินค้า' || displayStatus == T.get('status_preparing_val', 'th')) {
                                  displayStatus = T.get('status_preparing', lang);
                                }
                                return Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  color: cardColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12), 
                                    side: BorderSide(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300)
                                  ),
                                  child: ExpansionTile(
                                    iconColor: isDark ? Colors.white : Colors.black87,
                                    collapsedIconColor: isDark ? Colors.white70 : Colors.black54,
                                    leading: const Icon(Icons.receipt_long, color: Color(0xFF4A6B22)),
                                    title: Text('${T.get('total_price', lang)}: ฿${order['total']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)), 
                                    subtitle: Text('${order['date']} \nStatus: $displayStatus', style: const TextStyle(fontSize: 12, color: Colors.grey)), 
                                    children: items.map((item) {
                                      final prodName = getLocalizedProductName(item['name'], lang);
                                      return ListTile(
                                        tileColor: isDark ? Colors.black26 : Colors.grey.shade50,
                                        title: Text(prodName, style: TextStyle(fontSize: 13, color: textColor)), 
                                        trailing: Text('x ${item['quantity']}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor))
                                      );
                                    }).toList()
                                  )
                                );
                              }
                            )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          if (cart.isNotEmpty) Container(
            padding: const EdgeInsets.all(16), 
            color: cardColor, 
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                  children: [
                    Text(T.get('total_price', lang), style: TextStyle(fontWeight: FontWeight.bold, color: textColor)), 
                    Text('฿$total', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A6B22)))
                  ]
                ), 
                const SizedBox(height: 8), 
                SizedBox(
                  width: double.infinity, 
                  child: ElevatedButton(
                    onPressed: () => onCheckout(total), 
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B22)), 
                    child: Text(T.get('checkout_btn', lang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                  )
                )
              ]
            )
          ),
          InkWell(
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context, 
                  MaterialPageRoute(builder: (_) => const LoginScreen()), 
                  (r) => false
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0), // เพิ่มพื้นที่กดให้กว้างขึ้น
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center, // จัดให้อยู่ตรงกลาง
                children: [
                  const Icon(Icons.logout, color: Colors.red),
                  const SizedBox(width: 12), // ระยะห่างระหว่างไอคอนกับข้อความ
                  Text(
                    T.get('logout_btn', lang), 
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}