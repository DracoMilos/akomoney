import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'DeckBuilderScreen.dart';

// --------------------------- APP CHÍNH ---------------------------
class YuGiOhApp extends StatelessWidget {
  const YuGiOhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yu-Gi-Oh! Card Search',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E12),
        colorScheme: const ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// --------------------------- TRANG CHÍNH CÓ 2 TAB ---------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    CardSearchScreen(),
    FavoriteScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.white54,
        backgroundColor: Colors.black,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "Tìm kiếm",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Yêu thích",
          ),
        ],
      ),
    );
  }
}

// --------------------------- MÀN HÌNH TÌM KIẾM ---------------------------

class CardSearchScreen extends StatefulWidget {
  const CardSearchScreen({super.key});

  @override
  State<CardSearchScreen> createState() => _CardSearchScreenState();
}

class _CardSearchScreenState extends State<CardSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _cards = [];
  bool _loading = false;
  String _selectedType = "All";
  bool _isGridView = false;
  Set<int> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('favorites') ?? [];
    setState(() {
      _favoriteIds = saved.map(int.parse).toSet();
    });
  }

  Future<void> _toggleFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
    prefs.setStringList(
        'favorites', _favoriteIds.map((e) => e.toString()).toList());
  }

  Future<void> _searchCards() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() => _loading = true);
    try {
      final url =
          'https://db.ygoprodeck.com/api/v7/cardinfo.php?fname=${Uri.encodeComponent(query)}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> allCards = data['data'] ?? [];

        if (_selectedType != "All") {
          allCards = allCards.where((card) {
            final type = (card['type'] ?? '').toString().toLowerCase();
            if (_selectedType == "Monster") return type.contains("monster");
            if (_selectedType == "Spell") return type.contains("spell");
            if (_selectedType == "Trap") return type.contains("trap");
            return true;
          }).toList();
        }

        setState(() {
          _cards = allCards;
        });
      } else {
        setState(() => _cards = []);
      }
    } catch (e) {
      setState(() => _cards = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  String _getTypeIcon(String type) {
    type = type.toLowerCase();
    if (type.contains("monster")) return "⚔️";
    if (type.contains("spell")) return "📜";
    if (type.contains("trap")) return "🧱";
    return "❓";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tìm kiếm thẻ bài Yu-Gi-Oh!"),
        actions: [
          IconButton(
            tooltip: _isGridView ? "Xem danh sách" : "Xem dạng lưới",
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view_rounded),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Ô tìm kiếm
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên thẻ...',
                      filled: true,
                    ),
                    onSubmitted: (_) => _searchCards(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _searchCards,
                  child: const Text('Tìm'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeckBuilderScreen(),
                      ),
                    );
                  },
                  child: const Text('Card Collection'),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Bộ lọc
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFilterButton("All", "⭐"),
                _buildFilterButton("Monster", "⚔️"),
                _buildFilterButton("Spell", "📜"),
                _buildFilterButton("Trap", "🧱"),
              ],
            ),
            const SizedBox(height: 10),

            // Kết quả
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_cards.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "Không tìm thấy thẻ nào.",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              )
            else
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child:
                      _isGridView ? _buildGridView() : _buildListView(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      key: const ValueKey("listView"),
      itemCount: _cards.length,
      itemBuilder: (context, index) {
        final card = _cards[index];
        final id = card['id'] as int;
        final name = card['name'];
        final image = card['card_images'][0]['image_url'];
        final type = card['type'];

        return Card(
          color: const Color(0xFF1C1C22),
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: Image.network(image, width: 60),
            title: Text("${_getTypeIcon(type)} $name"),
            trailing: IconButton(
              icon: Icon(
                _favoriteIds.contains(id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: _favoriteIds.contains(id)
                    ? Colors.red
                    : Colors.white54,
              ),
              onPressed: () => _toggleFavorite(id),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CardDetailScreen(card: card, isFav: _favoriteIds.contains(id)),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      key: const ValueKey("gridView"),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.68,
      ),
      itemCount: _cards.length,
      itemBuilder: (context, index) {
        final card = _cards[index];
        final id = card['id'] as int;
        final image = card['card_images'][0]['image_url'];
        final name = card['name'];
        final type = card['type'];

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CardDetailScreen(card: card, isFav: _favoriteIds.contains(id)),
            ),
          ),
          child: Stack(
            children: [
              Card(
                color: const Color(0xFF1C1C22),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16)),
                        child: Image.network(image, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        "${_getTypeIcon(type)} $name",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                  icon: Icon(
                    _favoriteIds.contains(id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _favoriteIds.contains(id)
                        ? Colors.redAccent
                        : Colors.white54,
                  ),
                  onPressed: () => _toggleFavorite(id),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterButton(String type, String icon) {
    final isSelected = _selectedType == type;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isSelected ? Colors.deepPurpleAccent : Colors.grey[800],
        ),
        onPressed: () {
          setState(() => _selectedType = type);
          _searchCards();
        },
        child: Text("$icon $type"),
      ),
    );
  }
}

// --------------------------- TRANG FAVORITES ---------------------------

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<dynamic> _favoriteCards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('favorites') ?? [];

    if (saved.isEmpty) {
      setState(() {
        _favoriteCards = [];
        _loading = false;
      });
      return;
    }

    final ids = saved.join(',');
    final url = 'https://db.ygoprodeck.com/api/v7/cardinfo.php?id=$ids';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      setState(() {
        _favoriteCards = data['data'] ?? [];
        _loading = false;
      });
    } else {
      setState(() {
        _favoriteCards = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Danh sách yêu thích")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteCards.isEmpty
              ? const Center(child: Text("Chưa có thẻ nào được yêu thích"))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: _favoriteCards.length,
                  itemBuilder: (context, index) {
                    final card = _favoriteCards[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CardDetailScreen(card: card, isFav: true),
                        ),
                      ),
                      child: Card(
                        color: const Color(0xFF1C1C22),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16)),
                                child: Image.network(
                                  card['card_images'][0]['image_url'],
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text(
                                card['name'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// --------------------------- TRANG CHI TIẾT ---------------------------

class CardDetailScreen extends StatelessWidget {
  final dynamic card;
  final bool isFav;
  const CardDetailScreen({super.key, required this.card, this.isFav = false});

  @override
  Widget build(BuildContext context) {
    final image = card['card_images'][0]['image_url'];
    final desc = card['desc'] ?? 'Không có mô tả.';
    final atk = card['atk']?.toString() ?? '-';
    final def = card['def']?.toString() ?? '-';
    final level = card['level']?.toString() ?? '-';
    final attribute = card['attribute'] ?? '';
    final race = card['race'] ?? '';
    final type = card['type'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(card['name']),
        backgroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(image, height: 340),
            ),
            const SizedBox(height: 20),
            Text(type,
                style: const TextStyle(
                    color: Colors.amber, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("ATK: $atk | DEF: $def",
                style: const TextStyle(
                    color: Colors.lightBlueAccent, fontSize: 16)),
            Text("Level: $level | Attribute: $attribute",
                style: const TextStyle(
                    color: Colors.orangeAccent, fontSize: 16)),
            Text("Race: $race",
                style:
                    const TextStyle(color: Colors.greenAccent, fontSize: 16)),
            const SizedBox(height: 20),
            Text(desc,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
