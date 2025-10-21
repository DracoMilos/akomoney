import 'package:flutter/material.dart';

class DeckSearchCard extends StatelessWidget {
  final String name;
  final String type;       // ví dụ: "Effect Monster", "Spell Card", "Trap Card"
  final String race;       // ví dụ: "Warrior", "Field", "Quick-Play"
  final String attribute;  // ví dụ: "LIGHT", "DARK", "EARTH"
  final int level;
  final int atk;
  final int def;
  final String imageUrl;

  const DeckSearchCard({
    super.key,
    required this.name,
    required this.type,
    required this.race,
    required this.attribute,
    required this.level,
    required this.atk,
    required this.def,
    required this.imageUrl,
  });

  /// Xác định text hiển thị loại (Monster/Spell/Trap)
  String _getTypeDisplay() {
    final lowerType = type.toLowerCase();
    final lowerRace = race.toLowerCase();

    // SPELL
    if (lowerType.contains("spell")) {
      if (lowerRace.contains("quick")) return "Spell / Quick-Play Spell";
      if (lowerRace.contains("continuous")) return "Spell / Continuous Spell";
      if (lowerRace.contains("field")) return "Spell / Field Spell";
      if (lowerRace.contains("equip")) return "Spell / Equip Spell";
      if (lowerRace.contains("ritual")) return "Spell / Ritual Spell";
      return "Spell / Normal Spell";
    }

    // TRAP
    if (lowerType.contains("trap")) {
      if (lowerRace.contains("counter")) return "Trap / Counter Trap";
      if (lowerRace.contains("continuous")) return "Trap / Continuous Trap";
      return "Trap / Normal Trap";
    }

    // MONSTER
    if (lowerType.contains("monster")) {
      if (lowerType.contains("fusion")) return "Fusion Monster";
      if (lowerType.contains("synchro")) return "Synchro Monster";
      if (lowerType.contains("xyz")) return "Xyz Monster";
      if (lowerType.contains("link")) return "Link Monster";
      if (lowerType.contains("ritual")) return "Ritual Monster";
      return type;
    }

    return type;
  }

  /// Xác định màu chữ theo loại
  Color _getTypeColor() {
    if (type.toLowerCase().contains("spell")) return Colors.lightBlueAccent;
    if (type.toLowerCase().contains("trap")) return Colors.purpleAccent;
    if (type.toLowerCase().contains("monster")) return Colors.orangeAccent;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final displayType = _getTypeDisplay();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              imageUrl,
              width: 60,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  displayType,
                  style: TextStyle(
                    fontSize: 12,
                    color: _getTypeColor(),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (type.toLowerCase().contains("monster")) ...[
                  Text(
                    "$attribute / $race",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    "★$level   ATK $atk / DEF $def",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
