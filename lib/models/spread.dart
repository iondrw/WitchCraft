import 'package:uuid/uuid.dart';
import 'card.dart';

class SpreadData {
  final String id;
  final String title;
  late String description;
  final List<CardData> cards;
  final List<String> notes;

  SpreadData({
    String? id,
    required this.title,
    required this.description,
    List<CardData>? initialCards,
    List<String>? initialNotes,
  }) : id = id ?? const Uuid().v4(),
       cards = initialCards ?? [],
       notes = initialNotes ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'cards': cards.map((c) => c.toMap()).toList(),
      'notes': notes,
    };
  }

  factory SpreadData.fromMap(Map<String, dynamic> map) {
    return SpreadData(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      initialCards: map['cards'] != null
          ? (map['cards'] as List)
                .map((c) => CardData.fromMap(Map<String, dynamic>.from(c)))
                .toList()
          : [],
      initialNotes: map['notes'] != null ? List<String>.from(map['notes']) : [],
    );
  }
}
