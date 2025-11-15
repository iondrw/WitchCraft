import 'package:uuid/uuid.dart';
import 'package:witchcraft/models/tool.dart';

final _uuid = Uuid();

class ItemData extends Tool {
  final String id; // ID único de ItemData
  final List<Tool> info;

  ItemData({
    String? id, // opcional, se genera automáticamente si no se pasa
    required String imagePath,
    required String title,
    required String description,
    List<Tool>? initialInfo,
    bool favorit = false,
  }) : id = id ?? _uuid.v4(),
       info = initialInfo ?? [],
       super(
         imagePath: imagePath,
         title: title,
         description: description,
         favorit: favorit,
       );

  ItemData clone() {
    return ItemData(
      imagePath: imagePath,
      title: title,
      description: description,
      initialInfo: List<Tool>.from(info),
      favorit: favorit,
    );
  }
}
