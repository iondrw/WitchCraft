import 'package:uuid/uuid.dart';

class CardData {
  final String id;
  final String imagePath;
  final String title;
  final String description;
  final List<String> notes;

  CardData({
    String? id,
    required this.imagePath,
    required this.title,
    required this.description,
    List<String>? notes,
  }) : id = id ?? const Uuid().v4(),
       notes = notes ?? [];

  Map<String, dynamic> toMap({String? spreadId}) {
    return {
      'id': id,
      'spread_id': spreadId,
      'imagePath': imagePath,
      'title': title,
      'description': description,
      'notes': notes,
    };
  }

  factory CardData.fromMap(Map<String, dynamic> map) {
    return CardData(
      id: map['id'],
      imagePath: map['imagePath'],
      title: map['title'],
      description: map['description'],
      notes: map['notes'] != null ? List<String>.from(map['notes']) : [],
    );
  }
}
