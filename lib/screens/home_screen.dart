import 'package:flutter/material.dart';
import 'notification_screen.dart'; // 🌟 ดึงหน้าแจ้งเตือนเข้ามาใช้งาน
import '../main.dart';
import '../snack_logo.dart';
import '../utils/translations.dart';

class HomeScreen extends StatefulWidget {
  final Function(int, {String? category, String? search}) onChangePage;

  const HomeScreen({super.key, required this.onChangePage});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;

    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF9F9F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SnackLogo(size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          T.get('greeting', lang),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'SnackTrend Box',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.notifications_outlined,
                      size: 28,
                      color: textColor,
                    ),
                    onPressed: () {
                      // 🌟 สั่งให้เด้งไปหน้าแจ้งเตือน
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDark
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: TextField(
                  controller: searchController,
                  style: TextStyle(color: textColor),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty)
                      widget.onChangePage(2, search: value.trim());
                  },
                  decoration: InputDecoration(
                    hintText: T.get('search_hint', lang),
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    prefixIcon: IconButton(
                      icon: const Icon(Icons.search, color: Color(0xFF4A6B22)),
                      onPressed: () => widget.onChangePage(
                        2,
                        search: searchController.text.trim(),
                      ),
                    ),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2D3C1B)
                            : const Color(0xFFEDF1DC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).searchFieldLabel,
                        icon: const Icon(
                          Icons.tune,
                          size: 20,
                          color: Color(0xFF4A6B22),
                        ),
                        onPressed: () => widget.onChangePage(2),
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Material(
                color: isDark
                    ? const Color(0xFF263221)
                    : const Color(0xFF232D1F),
                elevation: 3,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => widget.onChangePage(1),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                T.get('trending_title', lang),
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                T.get('trending_desc', lang),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                T.get('check_box_status', lang),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2D3C1B)
                                : const Color(0xFFEDF1DC),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.all_inbox,
                            size: 40,
                            color: Color(0xFF4A6B22),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                T.get('view_by_category', lang),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryRow(
                _buildCategoryCard(
                  isDark,
                  Icons.health_and_safety,
                  T.get('healthy_title', lang),
                  T.get('healthy_desc', lang),
                  const Color(0xFFE8F5E9),
                  Colors.green.shade700,
                  () => widget.onChangePage(2, category: 'Healthy'),
                ),
                _buildCategoryCard(
                  isDark,
                  Icons.trending_up,
                  T.get('trendy_title', lang),
                  T.get('trendy_desc', lang),
                  const Color(0xFFE3F2FD),
                  Colors.blue.shade700,
                  () => widget.onChangePage(2, category: 'Trendy'),
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryRow(
                _buildCategoryCard(
                  isDark,
                  Icons.savings,
                  T.get('affordable_title', lang),
                  T.get('affordable_desc', lang),
                  const Color(0xFFFFF8E1),
                  Colors.amber.shade800,
                  () => widget.onChangePage(2, category: 'Affordable'),
                ),
                _buildCategoryCard(
                  isDark,
                  Icons.card_giftcard,
                  T.get('surprise_title', lang),
                  T.get('surprise_desc', lang),
                  const Color(0xFFF3E5F5),
                  Colors.purple.shade700,
                  () => widget.onChangePage(2, category: 'Surprise'),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E1E1E)
                      : const Color(0xFFEDF1DC).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.grey.shade800
                        : const Color(0xFFEDF1DC),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: Color(0xFF4A6B22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        T.get('healthy_motto', lang),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade300 : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryRow(Widget first, Widget second) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          const SizedBox(width: 16),
          Expanded(child: second),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    bool isDark,
    IconData icon,
    String title,
    String subtitle,
    Color lightColor,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return Material(
      color: isDark ? const Color(0xFF1E1E1E) : lightColor,
      elevation: 1,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 28, color: iconColor),
                  Icon(Icons.chevron_right, size: 18, color: iconColor),
                ],
              ),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.black45,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
