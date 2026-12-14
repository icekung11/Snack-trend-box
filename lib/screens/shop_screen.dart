import '../snack_logo.dart';
import 'package:flutter/material.dart';
import 'box_detail_screen.dart'; // 🌟 นำเข้าหน้าข้อมูลโภชนาการประจำกล่อง
import '../main.dart';
import '../utils/translations.dart';

class ShopScreen extends StatefulWidget {
  final Function(String, int) onSubscribe;
  final Function(String, int, int) onAddToCart;
  final String categoryFilter;
  final String searchQuery;

  const ShopScreen({
    super.key,
    required this.onSubscribe,
    required this.onAddToCart,
    required this.categoryFilter,
    required this.searchQuery,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late String activeCategory;
  final TextEditingController _internalSearchController =
      TextEditingController();

  final List<Map<String, dynamic>> allProducts = [
    {
      'name': 'อกไก่แผ่นอบกรอบลีน',
      'price': 45,
      'category': 'Healthy',
      'desc': 'โปรตีนสูง แคลต่ำไร้น้ำมัน เหมาะสำหรับคนควบคุมน้ำหนัก',
      'image':
          'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'กราโนล่าเบอร์รี่คลีน 0%',
      'price': 59,
      'category': 'Healthy',
      'desc': 'ไฟเบอร์สูง อิ่มท้องนาน ทานคู่กับโยเกิร์ตอร่อยมาก',
      'image':
          'https://images.unsplash.com/photo-1517881917430-e70dfb3610aa?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'นมอัลมอนด์คีโตสูตรจืด',
      'price': 35,
      'category': 'Healthy',
      'desc': 'วิตามินอีสูง บำรุงผิว ไม่มีน้ำตาลและสารกันบูด',
      'image':
          'https://images.unsplash.com/photo-1553456558-aff63285bdd1?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'เจลลี่บุกสไตล์เกาหลี (ฮิต)',
      'price': 49,
      'category': 'Trendy',
      'desc': 'สูตรเดียวกับ Karina aespa ทาน แคลอรี่ 0% หวานสดชื่น',
      'image':
          'https://images.unsplash.com/photo-1587314168485-3236d6710814?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'ชาหมักคอมบูชาสปาร์คกลิ้ง',
      'price': 89,
      'category': 'Trendy',
      'desc': 'ช่วยปรับสมดุลลำไส้ ระบบขับถ่ายดีเยี่ยม ซ่าสะใจ',
      'image':
          'https://images.unsplash.com/photo-1595981267035-7b04ca84a82d?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'มันหนึบเบนิฮารุกะคลีน',
      'price': 65,
      'category': 'Trendy',
      'desc': 'หวานธรรมชาติ 100% ไม่ใส่น้ำตาลเพิ่ม เคี้ยวหนึบหนับ',
      'image':
          'https://images.unsplash.com/photo-1596097569717-c45df03303a5?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'กล้วยน้ำว้าอบพลังงานแสงอาทิตย์',
      'price': 25,
      'category': 'Affordable',
      'desc': 'ราคาเบาๆ ได้พลังงานเต็มร้อย ของว่างคู่ใจคนประหยัด',
      'image':
          'https://images.unsplash.com/photo-1623428187969-5da2d87f8bf1?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'ถั่วรวมอบเกลือโซเดียมต่ำ',
      'price': 20,
      'category': 'Affordable',
      'desc': 'เคี้ยวเพลิน มีไขมันดีสูง โซเดียมต่ำไม่บวมน้ำ',
      'image':
          'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'ฟักทองอบกรอบแคลต่ำ',
      'price': 30,
      'category': 'Affordable',
      'desc': 'กรอบอร่อย ได้วิตามินเอ กินแทนมันฝรั่งทอดได้ดี',
      'image':
          'https://images.unsplash.com/photo-1506806732259-39c2d0268443?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'กล่องสุ่ม SnackTrend Mini',
      'price': 199,
      'category': 'Surprise',
      'desc': 'ลุ้นรับขนมสุขภาพยอดฮิตประจำเดือน 5 ชิ้นสุดคุ้ม',
      'image':
          'https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=500&auto=format&fit=crop&q=60',
    },
    {
      'name': 'Mystery Box พรีเมียมประจำเดือน',
      'price': 399,
      'category': 'Surprise',
      'desc': 'กล่องใหญ่จุใจ ลุ้นรับขนมนำเข้าและสินค้าลิมิเต็ด',
      'image':
          'https://images.unsplash.com/photo-1512909006721-3d6018887383?w=500&auto=format&fit=crop&q=60',
    },
  ];

  @override
  void initState() {
    super.initState();
    activeCategory = widget.categoryFilter;
    _internalSearchController.text = widget.searchQuery;
  }

  @override
  void didUpdateWidget(covariant ShopScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryFilter != widget.categoryFilter ||
        oldWidget.searchQuery != widget.searchQuery) {
      setState(() {
        activeCategory = widget.categoryFilter;
        _internalSearchController.text = widget.searchQuery;
      });
    }
  }

  String getLocalizedName(String name, String lang) {
    if (name == 'อกไก่แผ่นอบกรอบลีน') return T.get('prod_chicken_chips', lang);
    if (name == 'กราโนล่าเบอร์รี่คลีน 0%') return T.get('prod_granola', lang);
    if (name == 'นมอัลมอนด์คีโตสูตรจืด') return T.get('prod_almond_milk', lang);
    if (name == 'เจลลี่บุกสไตล์เกาหลี (ฮิต)') return T.get('prod_jelly', lang);
    if (name == 'ชาหมักคอมบูชาสปาร์คกลิ้ง') return T.get('prod_kombucha', lang);
    if (name == 'มันหนึบเบนิฮารุกะคลีน')
      return T.get('prod_sweet_potato', lang);
    if (name == 'กล้วยน้ำว้าอบพลังงานแสงอาทิตย์')
      return T.get('prod_banana', lang);
    if (name == 'ถั่วรวมอบเกลือโซเดียมต่ำ') return T.get('prod_nuts', lang);
    if (name == 'ฟักทองอบกรอบแคลต่ำ') return T.get('prod_pumpkin', lang);
    if (name == 'กล่องสุ่ม SnackTrend Mini')
      return T.get('prod_mystery_mini', lang);
    if (name == 'Mystery Box พรีเมียมประจำเดือน')
      return T.get('prod_mystery_premium', lang);
    return T.get(name, lang);
  }

  String getLocalizedDesc(String name, String lang, String defaultDesc) {
    if (name == 'อกไก่แผ่นอบกรอบลีน')
      return T.get('prod_chicken_chips_desc', lang);
    if (name == 'กราโนล่าเบอร์รี่คลีน 0%')
      return T.get('prod_granola_desc', lang);
    if (name == 'นมอัลมอนด์คีโตสูตรจืด')
      return T.get('prod_almond_milk_desc', lang);
    if (name == 'เจลลี่บุกสไตล์เกาหลี (ฮิต)')
      return T.get('prod_jelly_desc', lang);
    if (name == 'ชาหมักคอมบูชาสปาร์คกลิ้ง')
      return T.get('prod_kombucha_desc', lang);
    if (name == 'มันหนึบเบนิฮารุกะคลีน')
      return T.get('prod_sweet_potato_desc', lang);
    if (name == 'กล้วยน้ำว้าอบพลังงานแสงอาทิตย์')
      return T.get('prod_banana_desc', lang);
    if (name == 'ถั่วรวมอบเกลือโซเดียมต่ำ')
      return T.get('prod_nuts_desc', lang);
    if (name == 'ฟักทองอบกรอบแคลต่ำ') return T.get('prod_pumpkin_desc', lang);
    if (name == 'กล่องสุ่ม SnackTrend Mini')
      return T.get('prod_mystery_mini_desc', lang);
    if (name == 'Mystery Box พรีเมียมประจำเดือน')
      return T.get('prod_mystery_premium_desc', lang);
    return defaultDesc;
  }

  void _showProductDetails(
    BuildContext context,
    Map<String, dynamic> item,
    bool isDark,
  ) {
    int qty = 1;
    final lang = MyApp.of(context)?.language ?? 'th';
    final localizedName = getLocalizedName(item['name'], lang);
    final localizedDesc = getLocalizedDesc(item['name'], lang, item['desc']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: item['category'] == 'Surprise'
                          ? const SnackLogo(size: 120)
                          : Image.network(
                              item['image'] ?? '',
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 120,
                                    height: 120,
                                    color: isDark
                                        ? const Color(0xFF2D3C1B)
                                        : const Color(0xFFEDF1DC),
                                    child: const Icon(
                                      Icons.fastfood,
                                      size: 60,
                                      color: Color(0xFF4A6B22),
                                    ),
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          localizedName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      Text(
                        '฿${item['price']}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A6B22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    T.get('product_details', lang),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizedDesc,
                    style: const TextStyle(color: Colors.grey, height: 1.5),
                  ),
                  const SizedBox(height: 20),

                  // 🌟 เพิ่มเงื่อนไข: ถ้าเป็นสินค้าประเภทกล่องสุ่ม ให้มีปุ่มกดเข้าไปดูหน้าข้อมูลโภชนาการประจำกล่องตรงนี้เลย
                  if (item['name'].contains('กล่อง') ||
                      item['name'].contains('Box')) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BoxDetailScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.analytics_outlined,
                          color: Color(0xFF4A6B22),
                        ),
                        label: Text(
                          T.get('btn_nutrition', lang),
                          style: const TextStyle(
                            color: Color(0xFF4A6B22),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF4A6B22)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        T.get('quantity', lang),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.remove,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              onPressed: () => setModalState(() {
                                if (qty > 1) qty--;
                              }),
                            ),
                            Text(
                              '$qty',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              onPressed: () => setModalState(() {
                                qty++;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A6B22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        widget.onAddToCart(item['name'], item['price'], qty);
                        Navigator.pop(context);
                      },
                      child: Text(
                        '${T.get('btn_add_to_cart', lang)} - ฿${item['price'] * qty}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MyApp.of(context)?.isDarkMode ?? false;
    final lang = MyApp.of(context)?.language ?? 'th';

    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    List<Map<String, dynamic>> filteredProducts = allProducts.where((p) {
      bool matchesCategory =
          (activeCategory == 'All' || p['category'] == activeCategory);
      bool matchesSearch =
          _internalSearchController.text.isEmpty ||
          getLocalizedName(p['name'], lang).toLowerCase().contains(
            _internalSearchController.text.toLowerCase(),
          ) ||
          p['name'].toLowerCase().contains(
            _internalSearchController.text.toLowerCase(),
          );
      return matchesCategory && matchesSearch;
    }).toList();

    final categories = ['All', 'Healthy', 'Trendy', 'Affordable', 'Surprise'];

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF9F9F7),
      appBar: AppBar(
        title: Text(
          T.get('shop_title', lang),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _internalSearchController,
                onChanged: (v) => setState(() {}),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: T.get('shop_search', lang),
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey : Colors.black54,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: categories.length,
                itemBuilder: (context, idx) {
                  bool isSelected = activeCategory == categories[idx];
                  String catLabel = categories[idx];
                  if (catLabel == 'All') {
                    catLabel = T.get('all', lang);
                  } else if (catLabel == 'Healthy')
                    catLabel = T.get('healthy', lang);
                  else if (catLabel == 'Trendy')
                    catLabel = T.get('trendy', lang);
                  else if (catLabel == 'Affordable')
                    catLabel = T.get('affordable', lang);
                  else if (catLabel == 'Surprise')
                    catLabel = T.get('surprise', lang);

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: ChoiceChip(
                      label: Text(catLabel),
                      selected: isSelected,
                      selectedColor: const Color(0xFF4A6B22),
                      showCheckmark: false,
                      backgroundColor: isDark
                          ? Colors.grey.shade900
                          : Colors.grey.shade200,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.grey : Colors.black87),
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (selected) =>
                          setState(() => activeCategory = categories[idx]),
                    ),
                  );
                },
              ),
            ),
          ),
          if (filteredProducts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  T.get('no_products', lang),
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.builder(
                itemCount: filteredProducts.length,
                itemBuilder: (context, i) {
                  final item = filteredProducts[i];
                  final localizedName = getLocalizedName(item['name'], lang);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: cardColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _showProductDetails(context, item, isDark),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: item['category'] == 'Surprise'
                                  ? const SnackLogo(size: 60)
                                  : Image.network(
                                      item['image'] ?? '',
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                                width: 60,
                                                height: 60,
                                                color: isDark
                                                    ? const Color(0xFF2D3C1B)
                                                    : const Color(0xFFEDF1DC),
                                                child: const Icon(
                                                  Icons.fastfood,
                                                  color: Color(0xFF4A6B22),
                                                ),
                                              ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizedName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '฿${item['price']}',
                                    style: const TextStyle(
                                      color: Color(0xFF4A6B22),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4A6B22).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                T.get('btn_select', lang),
                                style: const TextStyle(
                                  color: Color(0xFF4A6B22),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
