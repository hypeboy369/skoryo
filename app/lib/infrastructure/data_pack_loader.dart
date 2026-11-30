import 'package:flutter/services.dart';
import 'package:game_core/game_core.dart';

Future<DataPack> loadDefaultDataPack({AssetBundle? bundle}) async {
  final source = bundle ?? rootBundle;
  final files = await Future.wait(
    DataPack.files.map(
      (name) async => MapEntry(
        name,
        await source.loadString('assets/data/default_tr/$name.json'),
      ),
    ),
  );
  final loaded = DataPack.load(Map.fromEntries(files));
  if (loaded.pack == null) throw FormatException(loaded.errors.join('\n'));
  return loaded.pack!;
}
