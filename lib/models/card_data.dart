class CardData {
  final String name;
  final String imageUrl;
  final String deckType; // "main", "extra", "side"
  final String category;

  CardData({
    required this.name,
    required this.imageUrl,
    required this.deckType,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'imageUrl': imageUrl,
        'deckType': deckType,
        'category': category,
      };

  factory CardData.fromJson(Map<String, dynamic> json) => CardData(
        name: json['name'],
        imageUrl: json['imageUrl'],
        deckType: json['deckType'],
        category: json['category'] ?? 'Unknown',
      );
}
