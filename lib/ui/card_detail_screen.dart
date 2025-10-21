import 'package:flutter/material.dart';

class CardDetailScreen extends StatelessWidget {
  final Map<String, dynamic> card;

  const CardDetailScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final imageUrl = card['card_images']?[0]?['image_url'];
    final name = card['name'] ?? 'Unknown Card';
    final desc = card['desc'] ?? 'No description available.';
    final atk = card['atk'];
    final def = card['def'];
    final level = card['level'];
    final type = card['type'];
    final race = card['race'];
    final attribute = card['attribute'];

    return Scaffold(
      backgroundColor: const Color(0xFF0E0C17),
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Colors.deepPurple.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- CỘT TRÁI: ẢNH LÁ BÀI ----------
            Expanded(
              flex: 4,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.amber.shade700, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.shade200.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: imageUrl != null
                      ? Image.network(imageUrl, fit: BoxFit.contain)
                      : const Icon(Icons.image_not_supported,
                          color: Colors.white54, size: 100),
                ),
              ),
            ),

            const SizedBox(width: 24),

            // ---------- CỘT PHẢI: THÔNG TIN + MÔ TẢ ----------
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- TÊN LÁ BÀI ---
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- KHUNG THÔNG TIN NGẮN ---
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade900.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade700, width: 1),
                    ),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        if (type != null)
                          Text("Type: $type",
                              style: const TextStyle(color: Colors.white)),
                        if (race != null)
                          Text("Race: $race",
                              style: const TextStyle(color: Colors.white)),
                        if (attribute != null)
                          Text("Attribute: $attribute",
                              style: const TextStyle(color: Colors.white)),
                        if (level != null)
                          Text("Level: $level",
                              style: const TextStyle(color: Colors.white)),
                        if (atk != null && def != null)
                          Text("ATK: $atk / DEF: $def",
                              style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- MÔ TẢ / HIỆU ỨNG ---
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: Colors.amber.shade700, width: 1),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          desc,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white70,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
