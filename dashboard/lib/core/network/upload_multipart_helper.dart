import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';

/// Builds a [MultipartFile] from a picked [XFile] by reading its bytes.
///
/// Bytes-based (not path/dart:io based) so uploads work on Flutter Web, where
/// `dart:io File` cannot read the picked blob. Used by every upload repo/cubit.
Future<MultipartFile> multipartFromXFile(XFile file) async {
  final bytes = await file.readAsBytes();
  return MultipartFile.fromBytes(bytes, filename: file.name);
}
