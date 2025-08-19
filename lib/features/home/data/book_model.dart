class Book {
  final String id;
  final String title;
  final double price;

  Book({required this.id, required this.title, required this.price});

  factory Book.fromMap(Map<String, dynamic> map, String docId) {
    return Book(
      id: docId,
      title: map['title'] ?? '',
      price: (map['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'price': price};
  }
}
