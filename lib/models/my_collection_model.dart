class MyCollection {
  final int? id;
  final String name;
  final String type;
  final String color;

  MyCollection({
    this.id,
    required this.name,
    required this.type,
    required this.color,
  });

  // Konversi ke Map untuk disimpan di database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'color': color,
    };
  }

  // Konversi dari Map untuk ditampilkan di UI
  factory MyCollection.fromMap(Map<String, dynamic> map) {
    return MyCollection(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      color: map['color'],
    );
  }
}
