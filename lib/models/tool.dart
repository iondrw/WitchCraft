import 'package:uuid/uuid.dart';

final _uuid = Uuid();

class Tool {
  final String id; // ID único
  final String? itemId; // ID del Item padre (si aplica)
  final String imagePath;
  final String title;
  final String description;
  List<String> notes; // Notas del usuario
  bool favorit; // Si es favorito

  Tool({
    String? id,
    this.itemId,
    required this.imagePath,
    required this.title,
    required this.description,
    List<String>? initialNotes,
    this.favorit = false,
  }) : id = id ?? _uuid.v4(),
       notes = initialNotes ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'imagePath': imagePath,
      'title': title,
      'description': description,
      'notes': notes, // Firestore acepta listas sin problema
      'favorit': favorit ? 1 : 0, // SQLite almacena boolean como 0/1
    };
  }

  factory Tool.fromMap(Map<String, dynamic> map) {
    return Tool(
      id: map['id'],
      itemId: map['itemId'],
      imagePath: map['imagePath'],
      title: map['title'],
      description: map['description'],
      initialNotes: map['notes'] != null ? List<String>.from(map['notes']) : [],
      favorit: map['favorit'] == 1 || map['favorit'] == true,
    );
  }
}
