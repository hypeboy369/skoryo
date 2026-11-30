import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'save_store.dart';

SaveStore createStore() => _FileStore();

class _FileStore extends SaveStore {
  Future<File> file(int slot) async => File(
    '${(await getApplicationSupportDirectory()).path}/${SaveStore.key(slot)}.gz',
  );
  @override
  Future<Uint8List?> read(int slot) async {
    final f = await file(slot);
    return await f.exists() ? f.readAsBytes() : null;
  }

  @override
  Future<void> write(int slot, Uint8List bytes) async {
    final f = await file(slot);
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(f.path);
  }
}
