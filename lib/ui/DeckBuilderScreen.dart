import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card_data.dart';
import 'deck_search_card.dart';


class DeckBuilderScreen extends StatefulWidget {
  const DeckBuilderScreen({super.key});

  @override
  State<DeckBuilderScreen> createState() => _DeckBuilderScreenState();
}

class _DeckBuilderScreenState extends State<DeckBuilderScreen> {
  List<CardData> mainDeck = [];
  List<CardData> extraDeck = [];
  List<CardData> sideDeck = [];
  List<CardData> searchResults = [];

  final TextEditingController _searchController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDecks();
    _searchCards("");
  }

  // 🧩 Tải deck từ local
  Future<void> _loadDecks() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      mainDeck = _decodeDeck(prefs.getStringList('mainDeck'));
      extraDeck = _decodeDeck(prefs.getStringList('extraDeck'));
      sideDeck = _decodeDeck(prefs.getStringList('sideDeck'));
    });
  }

  List<CardData> _decodeDeck(List<String>? data) {
    if (data == null) return [];
    return data.map((e) => CardData.fromJson(json.decode(e))).toList();
  }

  Future<void> _saveDecks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'mainDeck', mainDeck.map((e) => json.encode(e.toJson())).toList());
    await prefs.setStringList(
        'extraDeck', extraDeck.map((e) => json.encode(e.toJson())).toList());
    await prefs.setStringList(
        'sideDeck', sideDeck.map((e) => json.encode(e.toJson())).toList());
  }

  // 🔍 Tìm kiếm card
  Future<void> _searchCards(String query) async {
    setState(() => isLoading = true);
    final url = query.isEmpty
        ? 'https://db.ygoprodeck.com/api/v7/cardinfo.php?num=40&offset=0'
        : 'https://db.ygoprodeck.com/api/v7/cardinfo.php?fname=${Uri.encodeComponent(query)}';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['data'] != null) {
        setState(() {
          searchResults = (data['data'] as List)
              .map((card) => CardData(
                    name: card['name'],
                    imageUrl: card['card_images'][0]['image_url_small'],
                    deckType: _getDeckType(card['type']),
                    category: _getCardCategory(card['type']),
                  ))
              .toList();
        });
      }
    }
    setState(() => isLoading = false);
  }

  // 🧭 Phân loại deck (main hoặc extra)
  String _getDeckType(String cardType) {
    final t = cardType.toLowerCase();
    if (t.contains('fusion') ||
        t.contains('synchro') ||
        t.contains('xyz') ||
        t.contains('link')) {
      return 'extra';
    }
    return 'main';
  }

  // 🔹 Phân loại chi tiết card
  String _getCardCategory(String cardType) {
    final t = cardType.toLowerCase();

    if (t.contains('fusion') ||
        t.contains('synchro') ||
        t.contains('xyz') ||
        t.contains('link')) {
      return 'Extra Monster';
    } else if (t.contains('monster')) {
      if (t.contains('effect')) return 'Effect Monster';
      if (t.contains('ritual')) return 'Ritual Monster';
      if (t.contains('tuner')) return 'Tuner Monster';
      return 'Normal Monster';
    } else if (t.contains('spell')) {
      if (t.contains('quick')) return 'Quick-Play Spell';
      if (t.contains('continuous')) return 'Continuous Spell';
      if (t.contains('field')) return 'Field Spell';
      if (t.contains('equip')) return 'Equip Spell';
      if (t.contains('ritual')) return 'Ritual Spell';
      return 'Normal Spell';
    } else if (t.contains('trap')) {
      if (t.contains('counter')) return 'Counter Trap';
      if (t.contains('continuous')) return 'Continuous Trap';
      return 'Normal Trap';
    }
    return 'Unknown';
  }

  // 📊 Đếm loại card
  Map<String, int> _countCardTypes() {
    int monster = 0;
    int spell = 0;
    int trap = 0;
    int extraMonster = 0;

    for (final c in mainDeck) {
      final cat = c.category.toLowerCase();
      if (cat.contains('monster')) {
        monster++;
      } else if (cat.contains('spell')) {
        spell++;
      } else if (cat.contains('trap')) {
        trap++;
      }
    }

    extraMonster = extraDeck.length;

    return {
      'monster': monster,
      'spell': spell,
      'trap': trap,
      'extra': extraMonster,
    };
  }

  // ➕ Thêm card vào deck
  void _addToDeck(CardData card, String type) {
    setState(() {
      final newCard = CardData(
        name: card.name,
        imageUrl: card.imageUrl,
        deckType: type,
        category: card.category,
      );

      final totalCount = [
        ...mainDeck,
        ...extraDeck,
        ...sideDeck,
      ].where((c) => c.name == card.name).length;

        if (totalCount >= 3) {
          return;
        }

      List<CardData> targetDeck;
      int limit = 0;

      if (type == 'main') {
        targetDeck = mainDeck;
        limit = 60;
      } else if (type == 'extra') {
        targetDeck = extraDeck;
        limit = 15;
      } else {
        targetDeck = sideDeck;
        limit = 15;
      }

      if (targetDeck.length >= limit) {
        return;
      }

      final isExtraType = card.deckType == 'extra';
      if (type == 'main' && isExtraType) {
        return;
      }

      if (type == 'extra' && !isExtraType) {
        return;
      }

      targetDeck.add(newCard);
      _saveDecks();
    });
  }

  void _removeCard(String type, int index) {
    setState(() {
      if (type == "main") mainDeck.removeAt(index);
      if (type == "extra") extraDeck.removeAt(index);
      if (type == "side") sideDeck.removeAt(index);
      _saveDecks();
    });
  }

  // 🧮 Các nút chức năng
  void _shuffleDecks() {
    setState(() {
      mainDeck.shuffle();
      extraDeck.shuffle();
      sideDeck.shuffle();
      _saveDecks();
    });
  }

  void _sortDecks() {
    setState(() {
      mainDeck.sort((a, b) => a.name.compareTo(b.name));
      extraDeck.sort((a, b) => a.name.compareTo(b.name));
      sideDeck.sort((a, b) => a.name.compareTo(b.name));
      _saveDecks();
    });
  }

  void _clearDecks() {
    setState(() {
      mainDeck.clear();
      extraDeck.clear();
      sideDeck.clear();
      _saveDecks();
    });
  }

 // 🧱 Giao diện slot có thể tùy biến số lượng (slotCount)
Widget _buildDeckSection(String title, List<CardData> deck, String type, int flex, int slotCount) {
  // danh sách slot: nếu deck ngắn hơn slotCount -> có nhiều null (slot trống)
  final List<CardData?> slots = List.generate(slotCount, (i) {
    return i < deck.length ? deck[i] : null;
  });

  return Expanded(
    flex: flex,
    child: DragTarget<Object>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        final data = details.data;
        if (data is CardData) {
          _addToDeck(data, type);
        } else if (data is Map<String, dynamic>) {
          final CardData card = data["card"];
          final String from = data["from"];
          final int index = data["index"];
          if (from != type) {
            _removeCard(from, index);
            _addToDeck(card, type);
          }
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isActive = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black54,
            border: Border.all(
              color: isActive ? Colors.greenAccent : Colors.white24,
              width: isActive ? 3 : 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  "$title (${deck.length}/$slotCount)",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(6),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: slotCount >= 60 ? 10 : (slotCount >= 15 ? 8 : 6),
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 0.67,
                  ),
                  itemCount: slotCount,
                  itemBuilder: (context, index) {
                    final card = slots[index];
                    return DragTarget<Object>(
                      onWillAcceptWithDetails: (_) => true,
                      onAcceptWithDetails: (details) {
                        final data = details.data;
                        if (data is CardData) {
                          _addToDeck(data, type);
                        } else if (data is Map<String, dynamic>) {
                          final CardData movedCard = data["card"];
                          final String from = data["from"];
                          final int fromIndex = data["index"];
                       if (from == type && fromIndex >= 0 && fromIndex < deck.length && deck[fromIndex] == movedCard && index == fromIndex) {
                           return;
                          }
                          _removeCard(from, fromIndex);
                          _addToDeck(movedCard, type);
                        }
                      },
                      builder: (context, candidate, rejected) {
                        final hovering = candidate.isNotEmpty;
                        return GestureDetector(
                          onLongPress: () {
                            if (card != null) {
                              final idx = deck.indexOf(card);
                              if (idx != -1) _removeCard(type, idx);
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: hovering
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: card != null
                                ? Draggable<Map<String, dynamic>>(
                                    data: {"card": card, "from": type, "index": index},
                                    feedback: _buildCardThumb(card, small: true),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: _buildCardThumb(card),
                                    ),
                                    child: _buildCardThumb(card),
                                  )
                                : const Center(
                                    child: Text(
                                      '+',
                                      style: TextStyle(
                                          color: Colors.white24,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18),
                                    ),
                                  ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

  Widget _buildCardList() {
  if (isLoading) return const Center(child: CircularProgressIndicator());
  return DragTarget<Map<String, dynamic>>(
    onAcceptWithDetails: (data) {
      final from = data.data["from"];
      final index = data.data["index"];
      _removeCard(from, index);
    },
    builder: (context, candidateData, rejectedData) {
      return Column(
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search card...",
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white10,
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () => _searchCards(_searchController.text),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                final card = searchResults[index];
                return Draggable<CardData>(
                  data: card,
                  feedback: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: 90,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.network(
                            card.imageUrl,
                            width: 60,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                          Text(
                            card.name,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.5,
                    child: DeckSearchCard(
                      name: card.name,
                      attribute: card.category,
                      level: 0,
                      atk: 0,
                      def: 0,
                      imageUrl: card.imageUrl,
                    ),
                  ),
                  child: DeckSearchCard(
                    name: card.name,
                    attribute: card.category,
                    level: 0,
                    atk: 0,
                    def: 0,
                    imageUrl: card.imageUrl,
                  ),
                );
              },
            ),
          ),
        ],
      );
    },
  );
}
  Widget _buildCardThumb(CardData card, {bool small = false}) {
    return Container(
      width: small ? 45 : 55,
      height: small ? 65 : 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          card.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[900],
            child: const Center(
              child: Icon(Icons.image_not_supported, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _countCardTypes();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Deck Builder"),
        backgroundColor: Colors.redAccent,
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                // 🔘 Nút chức năng
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _shuffleDecks,
                        icon: const Icon(Icons.shuffle, size: 18),
                        label: const Text('Shuffle'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _sortDecks,
                        icon: const Icon(Icons.sort_by_alpha, size: 18),
                        label: const Text('Sort'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _clearDecks,
                        icon: const Icon(Icons.delete_forever, size: 18),
                        label: const Text('Clear'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),

                // 📊 Hiển thị thống kê
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Main: ${mainDeck.length} '
                    '(${count['monster']} Monster / ${count['spell']} Spell / ${count['trap']} Trap) | '
                    'Extra: ${extraDeck.length} (${count['extra']} Extra Monster) | '
                    'Side: ${sideDeck.length}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
               _buildDeckSection("Main Deck", mainDeck, "main", 4, 60),
               _buildDeckSection("Extra Deck", extraDeck, "extra", 1, 15),
               _buildDeckSection("Side Deck", sideDeck, "side", 1, 15),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black26,
              child: _buildCardList(),
            ),
          ),
        ],
      ),
    );
  }
}
