import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../services/secure_storage_service.dart';

/// Exposes a singleton-like SecureStorageService for the app.
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Exposes a shared Dio instance for the app (can be customized/overridden).
final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = ref.watch(dioProvider);

  // Pass the storage.readToken function directly as the tokenGetter. ApiClient
  // will call it before each request to get the latest token.
  return ApiClient(dio,
      tokenGetter: storage.readToken,
      deviceTokenGetter: storage.readDeviceToken);
});
