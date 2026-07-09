import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/core/errors/app_exceptions.dart';

part 'dio_client.g.dart';

@riverpod
Dio dioClient(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BDAPPS_BASE_URL'] ?? 'https://developer.bdapps.com',
      connectTimeout: const Duration(milliseconds: 8000),
      receiveTimeout: const Duration(milliseconds: 12000),
      headers: {
        'Content-Type': 'application/json;charset=utf-8',
        'Accept': 'application/json;charset=utf-8',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        // Logging request metrics cleanly during debug/evaluation
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) {
        final exception = _mapDioErrorToAppException(error);
        return handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: exception,
            message: exception.toString(),
          ),
        );
      },
    ),
  );

  return dio;
}

AppException _mapDioErrorToAppException(DioException error) {
  if (error.response != null) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data.containsKey('statusCode')) {
      return AppException.bdapps(
        statusCode: data['statusCode'].toString(),
        statusDetail: data['statusDetail']?.toString() ?? 'Unknown bdapps error',
      );
    }
    return AppException.network(
      message: error.message ?? 'Server error occurred',
      statusCode: error.response?.statusCode,
    );
  }
  return AppException.network(
    message: 'Connection timed out or network unavailable. Check internet connection.',
  );
}
