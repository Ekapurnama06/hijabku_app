class HijabModel {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final String material;
  final List<String> colors;
  final bool isFromApi;
  String? selectedColor;
  final int quantity;
  // Fitur Baru: Status Favorit (0 untuk false, 1 untuk true)
  int isFavorite;

  HijabModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.material = 'Voal Premium',
    this.colors = const [],
    this.isFromApi = false,
    this.selectedColor,
    this.quantity = 1,
    this.isFavorite = 0, // Default adalah tidak favorit
  });

  // Untuk konversi ke SQLite Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'material': material,
      'colors': colors.join(','), // List disimpan sebagai String CSV
      'isFromApi': isFromApi ? 1 : 0,
      'selectedColor': selectedColor,
      'quantity': quantity,
      'isFavorite': isFavorite, // Menyimpan status favorit
    };
  }

  // Digunakan saat mengambil data dari SQLite (Database)
  factory HijabModel.fromDatabase(Map<String, dynamic> map) {
    return HijabModel(
      id: map['id'],
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      imageUrl: map['imageUrl'] ?? map['image'] ?? '',
      category: map['category'] ?? 'Umum',
      material: map['material'] ?? 'Rayon',
      colors: map.containsKey('colors') && map['colors'] != null
          ? (map['colors'] as String).split(',')
          : [],
      selectedColor: map['selectedColor'],
      isFromApi: (map['isFromApi'] ?? 0) == 1,
      quantity: map['quantity'] ?? 1,
      isFavorite: map['isFavorite'] ?? 0, // Mengambil status favorit
    );
  }

  // Digunakan saat mengambil data dari API (JSON)
  factory HijabModel.fromJson(Map<String, dynamic> json) {
    return HijabModel(
      id: json['id'],
      name: json['name'] ?? 'Hijab Premium',
      description: json['description'] ?? 'Hijab berkualitas tinggi',
      price: double.tryParse(json['price'].toString()) ?? 50000.0,
      imageUrl: json['image'] ?? json['imageUrl'] ?? '',
      category: json['category'] ?? 'Umum',
      material: json['material'] ?? 'Voal Premium',
      colors: _parseColorsList(json['colors']),
      selectedColor: json['selectedColor'],
      isFromApi: true,
      quantity: json['quantity'] ?? 1,
      isFavorite: json['isFavorite'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'material': material,
      'price': price.toString(),
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'isFromApi': isFromApi ? 1 : 0,
      'quantity': quantity,
      'isFavorite': isFavorite,
    };
  }

  static List<String> _parseColorsList(dynamic colors) {
    if (colors == null) return ['Putih', 'Hitam', 'Cream'];
    if (colors is List) return colors.map((e) => e.toString()).toList();
    if (colors is String) return [colors];
    return ['Beige', 'Cokelat', 'Putih'];
  }

  HijabModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    String? material,
    List<String>? colors,
    bool? isFromApi,
    String? selectedColor,
    int? quantity,
    int? isFavorite,
  }) {
    return HijabModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      material: material ?? this.material,
      colors: colors ?? this.colors,
      isFromApi: isFromApi ?? this.isFromApi,
      selectedColor: selectedColor ?? this.selectedColor,
      quantity: quantity ?? this.quantity,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}