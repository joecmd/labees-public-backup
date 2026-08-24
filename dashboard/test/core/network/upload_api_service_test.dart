import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';

void main() {
  test('size guides use the dedicated protected upload endpoint', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    final service = UploadApiService(
      dio,
      baseUrl: 'https://api.example.test/api/v1',
    );

    final response = await service.uploadSizeGuide(
      MultipartFile.fromBytes(const [
        0x25,
        0x50,
        0x44,
        0x46,
      ], filename: 'shoe-size-guide.pdf'),
    );

    expect(adapter.options?.path, '/files/upload-size-guide');
    expect(adapter.options?.method, 'POST');
    final form = adapter.options?.data as FormData;
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'shoe-size-guide.pdf');
    expect(response.url, 'https://api.example.test/size-guide.pdf');
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? options;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    this.options = options;
    return ResponseBody.fromString(
      jsonEncode({
        'id': 'file-1',
        'url': 'https://api.example.test/size-guide.pdf',
      }),
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
