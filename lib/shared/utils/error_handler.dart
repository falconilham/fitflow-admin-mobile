import 'dart:convert';
import 'package:dio/dio.dart';

class ErrorHandler {
  static String parse(dynamic e, {String languageCode = 'id'}) {
    final isEn = languageCode.toLowerCase().startsWith('en');
    if (e is DioException) {
      final res = e.response;
      final dynamic rawData = res?.data;
      Map? data;
      if (rawData is Map) {
        data = rawData;
      } else if (rawData is String && rawData.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(rawData);
          if (decoded is Map) data = decoded;
        } catch (_) {}
      }
      if (data != null) {
        // Check for common error fields from backend (localized via Accept-Language)
        final error = data['error']?.toString().trim();
        final message = data['message']?.toString().trim();
        if (error != null && error.isNotEmpty) return error;
        if (message != null && message.isNotEmpty) return message;
      } else if (rawData is String && rawData.trim().isNotEmpty && !rawData.contains('<html')) {
        return rawData.trim();
      }

      // Fallback for Dio errors
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return isEn
              ? 'Connection timed out. Please try again.'
              : 'Koneksi timeout. Silakan coba lagi.';
        case DioExceptionType.connectionError:
          return isEn
              ? 'A network connection error occurred.'
              : 'Terjadi kesalahan koneksi jaringan.';
        case DioExceptionType.badResponse:
          final code = e.response?.statusCode;
          if (code == 404) {
            return isEn ? 'Service not found (404).' : 'Layanan tidak ditemukan (404).';
          }
          if (code == 403) {
            return isEn ? 'Access denied (403).' : 'Akses ditolak (403).';
          }
          if (code == 500) {
            return isEn ? 'Server error occurred (500).' : 'Terjadi kesalahan pada server (500).';
          }
          return isEn
              ? 'Invalid server response: $code'
              : 'Server memberikan respon tidak valid: $code';
        case DioExceptionType.cancel:
          return isEn ? 'Request cancelled.' : 'Permintaan dibatalkan.';
        default:
          return isEn
              ? 'Failed to connect to the server.'
              : 'Gagal terhubung ke server.';
      }
    }

    if (e is String && e.trim().isNotEmpty) return e;

    // Fallback for everything else
    final msg = e.toString();
    if (msg.contains('Exception: ')) return msg.replaceFirst('Exception: ', '');
    return isEn ? 'An unexpected error occurred.' : 'Terjadi kesalahan tidak terduga.';
  }
}
