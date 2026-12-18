import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CarnavalAdStore {
  CarnavalAdStore._();

  static const prefsKey = 'carnaval_ad_orders';

  static Future<List<Map<String, dynamic>>> list() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(prefsKey) ?? const [];
      final orders = <Map<String, dynamic>>[];
      for (final item in raw) {
        try {
          final decoded = jsonDecode(item);
          if (decoded is Map<String, dynamic>) orders.add(decoded);
        } catch (_) {}
      }
      return orders;
    } catch (_) {
      return const [];
    }
  }

  static Future<Map<String, dynamic>> save({
    required String planName,
    required String price,
    required String name,
    required String owner,
    required String whatsapp,
    required String category,
    required String address,
    required String payment,
  }) async {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final protocol =
        'FOLIA-${now.year}${two(now.month)}${two(now.day)}-'
        '${(now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}';
    final order = <String, dynamic>{
      'protocol': protocol,
      'plan': planName,
      'price': price,
      'name': name,
      'owner': owner,
      'whatsapp': whatsapp,
      'category': category,
      'address': address,
      'payment': payment,
      'created_at': now.toIso8601String(),
    };
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = [...?prefs.getStringList(prefsKey)];
      raw.add(jsonEncode(order));
      await prefs.setStringList(prefsKey, raw);
    } catch (_) {}
    return order;
  }
}
