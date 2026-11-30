import 'dart:typed_data';
import 'save_store_web.dart'
    if (dart.library.io) 'save_store_io.dart'
    as backend;

abstract class SaveStore {
  Future<Uint8List?> read(int slot);
  Future<void> write(int slot, Uint8List bytes);
  static String key(int slot) =>
      'career-${RangeError.checkValueInInterval(slot, 0, 3)}';
  static SaveStore platform() => backend.createStore();
}

class MemorySaveStore extends SaveStore {
  final _data = <int, Uint8List>{};
  @override
  Future<Uint8List?> read(int slot) async => _data[slot];
  @override
  Future<void> write(int slot, Uint8List bytes) async {
    _data[slot] = Uint8List.fromList(bytes);
  }
}
