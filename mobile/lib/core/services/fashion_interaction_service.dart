import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/network/dio_client.dart';

/// Privacy-bounded, best-effort fashion interaction collection.
///
/// Contact, address, and payment data are intentionally absent. Failed and
/// guest events queue locally, and analytics never blocks shopping actions.
class FashionInteractionService {
  FashionInteractionService._();

  static final FashionInteractionService instance =
      FashionInteractionService._();

  final String _sessionId =
      '${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';
  bool _flushing = false;

  Future<bool> isEnabled() async =>
      SharedPrefHelper.isInitialised &&
      await SharedPrefHelper.getString(
            SharedPrefKeys.fashionAnalyticsEnabled,
          ) !=
          'false';

  Future<void> setEnabled(bool enabled) async {
    await SharedPrefHelper.setData(
      SharedPrefKeys.fashionAnalyticsEnabled,
      enabled.toString(),
    );
    if (!enabled) {
      await SharedPrefHelper.removeData(
        SharedPrefKeys.pendingFashionInteractions,
      );
    } else {
      await flush();
    }
  }

  Future<void> track(
    String eventType, {
    String? productId,
    String? brandId,
    String? categoryId,
    String? orderId,
    List<String>? tags,
    String? selectedColor,
    String? selectedSize,
    String? query,
    String? sourceSurface,
    int? resultPosition,
    int? dwellTimeMs,
  }) async {
    try {
      await _track(
        eventType,
        productId: productId,
        brandId: brandId,
        categoryId: categoryId,
        orderId: orderId,
        tags: tags,
        selectedColor: selectedColor,
        selectedSize: selectedSize,
        query: query,
        sourceSurface: sourceSurface,
        resultPosition: resultPosition,
        dwellTimeMs: dwellTimeMs,
      );
    } catch (error) {
      debugPrint('[FashionInteractions] collection skipped: $error');
    }
  }

  Future<void> _track(
    String eventType, {
    String? productId,
    String? brandId,
    String? categoryId,
    String? orderId,
    List<String>? tags,
    String? selectedColor,
    String? selectedSize,
    String? query,
    String? sourceSurface,
    int? resultPosition,
    int? dwellTimeMs,
  }) async {
    if (!await isEnabled()) return;
    final trimmedQuery = query?.trim();
    final event = <String, dynamic>{
      'eventType': eventType,
      if (productId != null && productId.isNotEmpty) 'productId': productId,
      if (brandId != null && brandId.isNotEmpty) 'brandId': brandId,
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      if (tags != null && tags.isNotEmpty) 'tags': tags.take(30).toList(),
      if (selectedColor != null && selectedColor.isNotEmpty)
        'selectedColor': selectedColor,
      if (selectedSize != null && selectedSize.isNotEmpty)
        'selectedSize': selectedSize,
      if (trimmedQuery != null && trimmedQuery.isNotEmpty)
        'query': trimmedQuery.substring(0, min(200, trimmedQuery.length)),
      'sourceSurface': sourceSurface,
      'resultPosition': resultPosition,
      'dwellTimeMs': dwellTimeMs,
      'locale': PlatformDispatcher.instance.locale.toLanguageTag(),
      'sessionId': _sessionId,
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
    };
    event.removeWhere((_, value) => value == null);

    if (!await _isLoggedIn()) {
      await _enqueue(event);
      return;
    }
    try {
      await DioClient.getDio().post('/fashion-interactions', data: event);
      await flush();
    } catch (error) {
      debugPrint('[FashionInteractions] queued after send failure: $error');
      await _enqueue(event);
    }
  }

  Future<void> flush() async {
    if (_flushing || !await isEnabled() || !await _isLoggedIn()) {
      return;
    }
    final events = await _readQueue();
    if (events.isEmpty) return;
    _flushing = true;
    try {
      await DioClient.getDio().post(
        '/fashion-interactions/batch',
        data: {'events': events.take(50).toList()},
      );
      await _writeQueue(events.skip(50).toList());
    } catch (error) {
      debugPrint('[FashionInteractions] flush failed: $error');
    } finally {
      _flushing = false;
    }
  }

  Future<bool> _isLoggedIn() async {
    try {
      return await SharedPrefHelper.isLoggedIn();
    } catch (_) {
      return false;
    }
  }

  Future<void> _enqueue(Map<String, dynamic> event) async {
    final queue = await _readQueue()
      ..add(event);
    await _writeQueue(
      queue.length > 100 ? queue.sublist(queue.length - 100) : queue,
    );
  }

  Future<List<Map<String, dynamic>>> _readQueue() async {
    final raw = await SharedPrefHelper.getString(
      SharedPrefKeys.pendingFashionInteractions,
    );
    if (raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeQueue(List<Map<String, dynamic>> events) async {
    if (events.isEmpty) {
      await SharedPrefHelper.removeData(
        SharedPrefKeys.pendingFashionInteractions,
      );
      return;
    }
    await SharedPrefHelper.setData(
      SharedPrefKeys.pendingFashionInteractions,
      jsonEncode(events),
    );
  }
}
