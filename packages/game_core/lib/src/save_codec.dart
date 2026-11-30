import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';

import 'domain.dart';

typedef SaveMigration = Json Function(Json);

abstract final class SaveCodec {
  static const version = 1;
  static const Map<int, SaveMigration> _migrations = {};

  static Uint8List encode(World world, {String label = ''}) {
    final save = SaveGame(saveVersion: version, label: label, world: world);
    return GZipEncoder().encodeBytes(utf8.encode(jsonEncode(save.toJson())));
  }

  static SaveGame decode(List<int> bytes) {
    final value = jsonDecode(utf8.decode(GZipDecoder().decodeBytes(bytes)));
    if (value is! Json) throw const FormatException('Expected save object');
    var json = value;
    final original = json['saveVersion'];
    if (original is! int || original < 1 || original > version) {
      throw const FormatException('Unsupported save version');
    }
    for (var current = original; current < version; current++) {
      final migrate = _migrations[current];
      if (migrate == null) {
        throw StateError('Missing save migration for $current');
      }
      json = migrate(json);
    }
    return SaveGame.fromJson(json);
  }
}
