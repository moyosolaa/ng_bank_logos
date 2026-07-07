import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ng_bank.dart';

/// Internal class that manages fetching and caching of Nigerian bank logos data.
/// 
/// It guarantees zero-latency loading by aggressively using `SharedPreferences` 
/// and falling back to a pre-bundled JSON asset if the cache is empty.
class NgBankLogosManager {
  static const String _dataUrl =
      'https://cdn.jsdelivr.net/gh/Nigerian-Bank-Logos/ng-bank-logos@main/dist/banks_NGN.json';
  static const String _cacheKey = 'ng_bank_logos_data_cache';

  /// Fetches the list of Nigerian banks using an offline-first strategy.
  /// 
  /// 1. Tries to load from the local `SharedPreferences` cache.
  /// 2. If the cache is empty, loads from the bundled asset.
  /// 3. In both cases, silently fetches from the network in the background to update the cache for the next run.
  /// 4. If [forceRefresh] is true, immediately awaits a network fetch.
  Future<List<NgBank>> fetchBanks({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();

    if (!forceRefresh) {
      final cachedData = prefs.getString(_cacheKey);
      if (cachedData != null) {
        try {
          // Fetch from network in the background to keep cache fresh
          _fetchAndCache(prefs);
          return _parseBanks(cachedData);
        } catch (e) {
          debugPrint('Failed to parse cached bank data: $e');
        }
      } else {
        // Cache is empty, try loading from bundled asset
        try {
          final assetData = await rootBundle.loadString('packages/ng_bank_logos/lib/assets/banks_NGN.json');
          // Fetch from network in the background to keep cache fresh
          _fetchAndCache(prefs);
          return _parseBanks(assetData);
        } catch (e) {
          debugPrint('Failed to load asset bank data: $e');
        }
      }
    }

    // Fallback or force refresh
    return await _fetchAndCache(prefs);
  }

  Future<List<NgBank>> _fetchAndCache(SharedPreferences prefs) async {
    try {
      final response = await http.get(Uri.parse(_dataUrl));

      if (response.statusCode == 200) {
        final jsonDataString = response.body;
        
        // Save to cache
        await prefs.setString(_cacheKey, jsonDataString);

        return _parseBanks(jsonDataString);
      } else {
        throw Exception('Failed to load bank logos data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error while fetching bank logos: $e');
    }
  }

  List<NgBank> _parseBanks(String jsonString) {
    final Map<String, dynamic> decodedData = jsonDecode(jsonString);
    final List<dynamic> banksJson = decodedData['banks'] ?? [];

    return banksJson
        .map((json) => NgBank.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
