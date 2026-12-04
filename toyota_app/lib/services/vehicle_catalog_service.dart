import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Vehicle make/model suggestions for Add Vehicle, backed by NHTSA's vPIC
/// API — free, no key, no quota, unlike api-ninjas.com/cars which gates
/// its actual car data behind a paid plan. Only used to power autocomplete;
/// callers must keep the underlying fields free text, since vPIC won't know
/// every make/model a user might type.
class VehicleCatalogService {
  VehicleCatalogService._();
  static final instance = VehicleCatalogService._();

  static const _base = 'https://vpic.nhtsa.dot.gov/api/vehicles';
  static const _timeout = Duration(seconds: 6);

  List<String>? _makesCache;
  final Map<String, List<String>> _modelsCache = {};

  Future<List<String>> fetchMakes() async {
    final cached = _makesCache;
    if (cached != null) return cached;
    final results = await _get('$_base/GetMakesForVehicleType/car?format=json');
    final makes = results
        .map((r) => (r['MakeName'] as String? ?? '').trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    _makesCache = makes;
    return makes;
  }

  Future<List<String>> fetchModels(String make) async {
    final key = make.trim().toUpperCase();
    final cached = _modelsCache[key];
    if (cached != null) return cached;
    final results = await _get(
      '$_base/GetModelsForMake/${Uri.encodeComponent(make.trim())}?format=json',
    );
    final models = results
        .map((r) => (r['Model_Name'] as String? ?? '').trim())
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    _modelsCache[key] = models;
    return models;
  }

  Future<List<Map<String, dynamic>>> _get(String url) async {
    try {
      final res = await http.get(Uri.parse(url)).timeout(_timeout);
      if (res.statusCode != 200) return const [];
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return (body['Results'] as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('VehicleCatalogService request failed: $e');
      return const [];
    }
  }
}
