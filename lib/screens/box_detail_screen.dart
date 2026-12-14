import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/translations.dart';
import 'qr_scanner_screen.dart';

class BoxDetailScreen extends StatelessWidget {
  const BoxDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;
    
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF9F9F7),
      appBar: AppBar(
        title: Text(T.get('detail_title', lang), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2D3C1B) : const Color(0xFFEDF1DC), 
                  borderRadius: BorderRadius.circular(24)
                ),
                child: const Icon(Icons.inventory_2, size: 100, color: Color(0xFF4A6B22)),
              ),
            ),
            const SizedBox(height: 24),
            Text('MAY BOX (K-Healthy Edition)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
            Text(T.get('sample_snacks', lang), style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold)),
            const Divider(height: 32),
            
            Text(T.get('nutrition_facts', lang), style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 10),
            _buildNutritionRow(T.get('approx_calories_title', lang), T.get('approx_calories_val', lang)),
            _buildNutritionRow(T.get('benefits_title', lang), T.get('benefits_val', lang)),
            _buildNutritionRow(T.get('advice_title', lang), T.get('advice_val', lang)),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QRScannerScreen()),
                  );
                },
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                label: Text(T.get('scan_review_qr', lang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A6B22)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
          Text(desc, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}