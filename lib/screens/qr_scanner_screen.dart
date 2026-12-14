import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/translations.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isFlashOn = false;
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // จำลองการพบ QR Code อัตโนมัติหลังจากเปิดหน้า 2.5 วินาที
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted && !_hasScanned) {
        _triggerScanResult();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _triggerScanResult() {
    setState(() => _hasScanned = true);
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 20),

              // --- รูปปกวิดีโอจำลอง ---
              Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      'https://images.unsplash.com/photo-1587314168485-3236d6710814?w=800&auto=format&fit=crop&q=80',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 180,
                        color: const Color(0xFFEDF1DC),
                        child: const Icon(Icons.video_library,
                            size: 60, color: Color(0xFF4A6B22)),
                      ),
                    ),
                  ),
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                        color: Colors.amber, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow,
                        size: 36, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                T.get('scan_result_title', lang),
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                T.get('scan_result_desc', lang),
                style: const TextStyle(
                    color: Colors.grey, fontSize: 13, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // --- ข้อมูลโภชนาการพรีวิว ---
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2D3C1B)
                      : const Color(0xFFEDF1DC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('พลังงาน',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold)),
                        Text('600 kcal',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A6B22))),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('วิตามินหลัก',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold)),
                        Text('A, B, Fiber',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A6B22))),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('รีวิวโดย',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold)),
                        Text('Influencer ⭐ 4.9',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A6B22))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- ปุ่มกด ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(T.get('scan_demo_desc', lang))));
                  },
                  icon: const Icon(Icons.play_circle_fill, color: Colors.white),
                  label: Text(T.get('view_review_btn', lang),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A6B22),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _hasScanned = false);
                },
                child: Text(T.get('close_btn', lang),
                    style: const TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      if (mounted) {
        setState(() => _hasScanned = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(T.get('qr_scanner_title', lang),
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off,
                color: _isFlashOn ? Colors.amber : Colors.white),
            onPressed: () => setState(() => _isFlashOn = !_isFlashOn),
          ),
        ],
      ),
      body: ColoredBox(
        color: _isFlashOn ? Colors.white12 : Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              // --- จำลองแสงไฟฉาย ---

              // --- กรอบพื้นที่สแกนกล้อง ---
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (!_hasScanned) _triggerScanResult();
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 260,
                                height: 260,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.white24, width: 2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),

                              // --- เลเซอร์สแกนแบบเคลื่อนไหว ---
                              AnimatedBuilder(
                                animation: _animationController,
                                builder: (context, child) {
                                  return Positioned(
                                    top:
                                        10 + (_animationController.value * 230),
                                    child: Container(
                                      width: 240,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7FA851),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF7FA851)
                                                .withOpacity(0.8),
                                            blurRadius: 10,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // --- มุมกรอบสแกน 4 มุม ---
                              ..._buildCornerBrackets(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            T.get('scanning_hint', lang),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- แถบเครื่องมือด้านล่าง ---
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildToolButton(
                      icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
                      label: T.get('flash_toggle', lang),
                      onTap: () => setState(() => _isFlashOn = !_isFlashOn),
                    ),
                    _buildToolButton(
                      icon: Icons.photo_library_outlined,
                      label: T.get('gallery_picker', lang),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(T.get('scan_toast', lang))));
                        _triggerScanResult();
                      },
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

  List<Widget> _buildCornerBrackets() {
    const size = 30.0;
    const thickness = 4.0;
    const color = Color(0xFF4A6B22);

    return [
      // มุมบนซ้าย
      Positioned(top: 0, left: 0, child: Container(width: size, height: thickness, color: color)),
      Positioned(top: 0, left: 0, child: Container(width: thickness, height: size, color: color)),
      // มุมบนขวา
      Positioned(top: 0, right: 0, child: Container(width: size, height: thickness, color: color)),
      Positioned(top: 0, right: 0, child: Container(width: thickness, height: size, color: color)),
      // มุมล่างซ้าย
      Positioned(bottom: 0, left: 0, child: Container(width: size, height: thickness, color: color)),
      Positioned(bottom: 0, left: 0, child: Container(width: thickness, height: size, color: color)),
      // มุมล่างขวา
      Positioned(bottom: 0, right: 0, child: Container(width: size, height: thickness, color: color)),
      Positioned(bottom: 0, right: 0, child: Container(width: thickness, height: size, color: color)),
    ];
  }

  Widget _buildToolButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
