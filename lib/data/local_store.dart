import 'package:flutter/services.dart';

/// Native app-local storage without any external Flutter package.
abstract class LocalStore {
  Future<String?> read();
  Future<void> write(String data);
}

class NativeLocalStore implements LocalStore {
  static const channel = MethodChannel('com.krtsgroup.krts_mini_katalog/store');
  @override
  Future<String?> read() => channel.invokeMethod<String>('read');
  @override
  Future<void> write(String data) async {
    await channel.invokeMethod<void>('write', data);
  }
}

/// Injectable storage for tests; never used for a normal Android/iOS launch.
class MemoryLocalStore implements LocalStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String data) async {
    value = data;
  }
}
