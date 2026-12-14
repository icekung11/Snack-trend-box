import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Import หน้าจอทั้งหมดที่ใช้ในแอป ---
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/my_box_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/profile_screen.dart';
import 'firebase_options.dart'; 
import 'utils/translations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); 
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;
  String _language = 'th';

  bool get isDarkMode => _isDarkMode;
  String get language => _language;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _language = prefs.getString('language') ?? 'th';
    });
  }

  void toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDarkMode = value;
    });
  }

  void setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    setState(() {
      _language = lang;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SnackTrend Box',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9F7),
        colorSchemeSeed: const Color(0xFF4A6B22),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorSchemeSeed: const Color(0xFF7FA851),
        brightness: Brightness.dark,
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const LoginScreen(), // เริ่มต้นที่หน้า Login
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // --- ตัวแปรเก็บข้อมูลผู้ใช้ ---
  int userPoints = 1250;
  String userPlan = "ยังไม่ได้สมัครสมาชิก";
  String userName = "สมาชิก"; 
  List<Map<String, dynamic>> cartItems = [];
  List<Map<String, dynamic>> orderHistory = [];
  bool isCheckInDone = false;
  bool isReviewDone = false;

  // --- ตัวแปรสำหรับการค้นหาและ Filter ข้ามหน้า ---
  String shopCategoryFilter = 'All';
  String shopSearchQuery = '';

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late String _userId; 

  @override
  void initState() {
    super.initState();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      // 🌟 เปลี่ยนจาก currentUser.uid เป็นการดึงชื่อหน้า @ ของอีเมลมาใช้เป็น Document ID
      final providers = currentUser.providerData.map((provider) => provider.providerId);
      final usesGoogleOnly =
          providers.contains('google.com') && !providers.contains('password');
      final emailName = currentUser.email?.split('@')[0];
      // Existing password accounts already store their profiles under this key.
      // New Google accounts use their Firebase UID to avoid email-prefix collisions.
      _userId = usesGoogleOnly ? currentUser.uid : emailName ?? currentUser.uid;
      _initFirebase(currentUser.displayName ?? emailName ?? 'สมาชิก');
    }
  }

  // โหลดและติดตามข้อมูลจาก Firebase แบบ Real-time
  void _initFirebase(String defaultName) async {
    final docRef = _db.collection('users').doc(_userId);
    final docSnap = await docRef.get();
    
    // ถ้าผู้ใช้ใหม่ยังไม่มีข้อมูล ให้สร้างโครงสร้างเริ่มต้น
    if (!docSnap.exists) {
      await docRef.set({
        'points': 1250,
        'plan': 'ยังไม่ได้สมัครสมาชิก',
        'userName': defaultName,
        'cart': [],
        'history': [],
        'checkin': false,
        'review': false,
      });
    } else {
      // ผู้ใช้เก่าเข้าแอปใหม่ บังคับรีเซ็ตปุ่มภารกิจประจำวันให้เป็น false
      await docRef.update({'checkin': false, 'review': false});
    }

    docRef.snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        if(mounted) {
          setState(() {
            userPoints = data['points'] ?? 1250;
            userPlan = data['plan'] ?? "ยังไม่ได้สมัครสมาชิก";
            userName = data['userName'] ?? defaultName;
            isCheckInDone = data['checkin'] ?? false;
            isReviewDone = data['review'] ?? false;
            
            if (data['cart'] != null) {
              cartItems = List<Map<String, dynamic>>.from(data['cart']);
            } else {
              cartItems = [];
            }

            if (data['history'] != null) {
              orderHistory = List<Map<String, dynamic>>.from(data['history']);
            } else {
              orderHistory = [];
            }
          });
        }
      }
    });
  }

  Future<void> _updateCloud(Map<String, dynamic> data) async {
    await _db.collection('users').doc(_userId).update(data);
  }

  // 🌟 1. ฟังก์ชันเปลี่ยนชื่อ
  void updateUserName(String newName) {
    _updateCloud({'userName': newName});
  }

  // 🌟 2. ฟังก์ชันสลับหน้า (รองรับการรับค่า Filter ไปหน้า Shop ด้วย)
  void changePage(int index, {String category = 'All', String search = ''}) {
    setState(() { 
      _currentIndex = index; 
      shopCategoryFilter = category; 
      shopSearchQuery = search; 
    });
  }

  // 🌟 3. ฟังก์ชันสมัครแพ็กเกจ (หน้า Shop)
  void subscribe(String planName, int price) {
    int newPoints = userPoints + (price ~/ 10);
    _updateCloud({'plan': planName, 'points': newPoints});
    final lang = MyApp.of(context)?.language ?? 'th';
    String localizedMsg = T.get('subscribe_toast', lang).replaceAll('{name}', planName);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedMsg)));
  }

  // 🌟 4. ฟังก์ชันเพิ่มลงตะกร้าพร้อมจำนวน (หน้า Shop)
  void addToCart(String name, int price, int qty) {
    List<Map<String, dynamic>> currentCart = List.from(cartItems);
    int index = currentCart.indexWhere((i) => i['name'] == name);
    if (index >= 0) {
      currentCart[index]['quantity'] += qty; // ถ้ามีอยู่แล้วให้บวกจำนวนเพิ่ม
    } else {
      currentCart.add({'name': name, 'price': price, 'quantity': qty}); // ถ้ายังไม่มีให้เพิ่มใหม่
    }
    _updateCloud({'cart': currentCart});
    
    final lang = MyApp.of(context)?.language ?? 'th';
    // Translate product name to local language if applicable, but since name is stored in DB, we just show it.
    String localizedName = T.get(name, lang);
    if (localizedName == name) {
      // Find key in translation mapping if it matches products
      if (name == 'อกไก่แผ่นอบกรอบลีน') {
        localizedName = T.get('prod_chicken_chips', lang);
      } else if (name == 'กราโนล่าเบอร์รี่คลีน 0%') localizedName = T.get('prod_granola', lang);
      else if (name == 'นมอัลมอนด์คีโตสูตรจืด') localizedName = T.get('prod_almond_milk', lang);
      else if (name == 'เจลลี่บุกสไตล์เกาหลี (ฮิต)') localizedName = T.get('prod_jelly', lang);
      else if (name == 'ชาหมักคอมบูชาสปาร์คกลิ้ง') localizedName = T.get('prod_kombucha', lang);
      else if (name == 'มันหนึบเบนิฮารุกะคลีน') localizedName = T.get('prod_sweet_potato', lang);
      else if (name == 'กล้วยน้ำว้าอบพลังงานแสงอาทิตย์') localizedName = T.get('prod_banana', lang);
      else if (name == 'ถั่วรวมอบเกลือโซเดียมต่ำ') localizedName = T.get('prod_nuts', lang);
      else if (name == 'ฟักทองอบกรอบแคลต่ำ') localizedName = T.get('prod_pumpkin', lang);
      else if (name == 'กล่องสุ่ม SnackTrend Mini') localizedName = T.get('prod_mystery_mini', lang);
      else if (name == 'Mystery Box พรีเมียมประจำเดือน') localizedName = T.get('prod_mystery_premium', lang);
    }
    
    String localizedMsg = T.get('added_to_cart_toast', lang)
        .replaceAll('{name}', localizedName)
        .replaceAll('{qty}', qty.toString());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedMsg)));
  }

  // 🌟 5. ฟังก์ชันลบสินค้าออกจากตะกร้า (หน้า Profile)
  void removeFromCart(int index) {
    List<Map<String, dynamic>> currentCart = List.from(cartItems);
    currentCart.removeAt(index);
    _updateCloud({'cart': currentCart});
  }

  // 🌟 6. ฟังก์ชันชำระเงิน นำเข้าประวัติการสั่งซื้อ (หน้า Profile)
  void checkout(int total) {
    int newPoints = userPoints + (total ~/ 10);
    List<Map<String, dynamic>> updatedHistory = List.from(orderHistory);
    final lang = MyApp.of(context)?.language ?? 'th';
    updatedHistory.add({
      'date': DateTime.now().toString().substring(0, 16),
      'items': List.from(cartItems),
      'total': total,
      'status': T.get('status_preparing_val', 'th') // Keep status in DB as Thai, but display translated in UI
    });

    _updateCloud({
      'points': newPoints,
      'cart': [], // เคลียร์ตะกร้า
      'history': updatedHistory // บันทึกประวัติ
    });
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T.get('checkout_success', lang))));
  }

  // 🌟 7. ฟังก์ชันทำภารกิจประจำวัน (หน้า Rewards)
  void doTask(int points, String taskType) {
    int newPoints = userPoints + points;
    final lang = MyApp.of(context)?.language ?? 'th';
    if (taskType == 'checkin') {
      _updateCloud({'checkin': true, 'points': newPoints});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T.get('mission_checkin_success', lang))));
    } else if (taskType == 'review') {
      _updateCloud({'review': true, 'points': newPoints});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T.get('mission_review_success', lang))));
    }
  }

  // 🌟 8. ฟังก์ชันแลกของรางวัล (หน้า Rewards)
  void redeemReward(int cost, String rewardName) {
    final lang = MyApp.of(context)?.language ?? 'th';
    if (userPoints >= cost) {
      int newPoints = userPoints - cost;
      _updateCloud({'points': newPoints});
      
      String localizedReward = T.get(rewardName, lang);
      if (rewardName == 'ส่งฟรี 1 ครั้ง') {
        localizedReward = T.get('reward_free_shipping', lang);
      } else if (rewardName == 'ส่วนลด 50 บาท') localizedReward = T.get('reward_discount_50', lang);
      else if (rewardName == 'Mystery Snack') localizedReward = T.get('reward_mystery_snack', lang);

      String localizedMsg = T.get('reward_success', lang).replaceAll('{name}', localizedReward);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedMsg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;

    // --- โหลดหน้าจอทั้งหมดเตรียมพร้อมไว้ใน List ---
    final screens = [
      HomeScreen(
        onChangePage: (index, {category, search}) => changePage(index, category: category ?? 'All', search: search ?? '')
      ),
      MyBoxScreen(
        history: orderHistory // โยนประวัติไปแปลงเป็นพัสดุหน้า Box
      ), 
      ShopScreen(
        onSubscribe: subscribe, 
        onAddToCart: addToCart, 
        categoryFilter: shopCategoryFilter, 
        searchQuery: shopSearchQuery
      ),
      RewardsScreen(
        points: userPoints, 
        isCheckInDone: isCheckInDone, 
        isReviewDone: isReviewDone, 
        onDoTask: doTask, 
        onRedeem: redeemReward
      ),
      ProfileScreen(
        userName: userName, 
        plan: userPlan, 
        points: userPoints, 
        cart: cartItems, 
        history: orderHistory, 
        onRemove: removeFromCart, 
        onCheckout: checkout, 
        onUpdateName: updateUserName 
      ),
    ];

    return Scaffold(
      // ควบคุมการเปลี่ยนหน้าด้วย IndexedStack จะทำให้แอปโหลดเร็วขึ้น ไม่ต้องรีเฟรชหน้าใหม่
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var index = 0; index < screens.length; index++)
            MediaQuery.removeViewInsets(
              context: context,
              removeBottom: index != _currentIndex,
              child: screens[index],
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => changePage(index), // หากผู้ใช้กดเปลี่ยนหน้าจากเมนูด้านล่าง จะล้างการค้นหาออก
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAF5),
        elevation: 6,
        selectedItemColor: isDark ? const Color(0xFFA4C579) : const Color(0xFF4A6B22),
        unselectedItemColor: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined), 
            activeIcon: const Icon(Icons.home), 
            label: T.get('nav_home', lang)
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.all_inbox_outlined), 
            activeIcon: const Icon(Icons.all_inbox), 
            label: T.get('nav_box', lang)
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_bag_outlined), 
            activeIcon: const Icon(Icons.shopping_bag), 
            label: T.get('nav_shop', lang)
          ),
          BottomNavigationBarItem(
            icon: Badge(label: Text('$userPoints'), backgroundColor: Colors.amber.shade700, child: const Icon(Icons.card_giftcard_outlined)), 
            activeIcon: const Icon(Icons.card_giftcard), 
            label: T.get('nav_rewards', lang)
          ),
          BottomNavigationBarItem(
            icon: Badge(isLabelVisible: cartItems.isNotEmpty, label: Text('${cartItems.length}'), backgroundColor: Colors.red, child: const Icon(Icons.person_outline)), 
            activeIcon: const Icon(Icons.person), 
            label: T.get('nav_profile', lang)
          ),
          ],
      ),
    );
  }
}
