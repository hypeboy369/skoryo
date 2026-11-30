import 'dart:convert';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'save_store.dart';

SaveStore createStore() => _BrowserStore();

class _BrowserStore extends SaveStore {
  @override
  Future<Uint8List?> read(int slot) async {
    final s = web.window.localStorage.getItem(SaveStore.key(slot));
    return s == null ? null : base64Decode(s);
  }

  @override
  Future<void> write(int slot, Uint8List bytes) async =>
      web.window.localStorage.setItem(SaveStore.key(slot), base64Encode(bytes));
}
