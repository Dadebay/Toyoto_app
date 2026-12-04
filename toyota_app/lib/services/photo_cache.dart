import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// A local, on-device cache of photos as JPEG files, one per key under a
/// given subfolder — backs both vehicle photos and the user's own profile
/// photo. Firestore's base64 field is the cross-device source of truth
/// ([AppState] syncs it there), but the UI reads from this cache — no
/// base64 decode on every rebuild, and the photo is still there if the
/// device is offline before Firestore has a chance to respond.
class PhotoCache {
  PhotoCache._(this._folder);

  static final vehicles = PhotoCache._('vehicle_photos');
  static final profile = PhotoCache._('profile_photos');

  final String _folder;

  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_folder');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> save(String key, Uint8List bytes) async {
    final dir = await _dir();
    final file = File('${dir.path}/$key.jpg');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String?> existingPath(String key) async {
    final dir = await _dir();
    final file = File('${dir.path}/$key.jpg');
    return await file.exists() ? file.path : null;
  }

  Future<void> delete(String key) async {
    final dir = await _dir();
    final file = File('${dir.path}/$key.jpg');
    if (await file.exists()) await file.delete();
  }
}
