import 'package:dio/dio.dart';

const sessionEndCodes = {
  'SESSION_EXPIRED',
  'PASSWORD_CHANGED',
  'REVOKED_BY_OWNER',
  'TOKEN_REUSE',
  'SESSION_INVALID',
  'SERVER_RESTORE',
};

class ErrorDetail {
  const ErrorDetail({this.field, required this.message, this.meta = const {}});
  final String? field;
  final String message;
  final Map<String, dynamic> meta;
}

class ApiException implements Exception {
  const ApiException({
    required this.code,
    this.message = '',
    this.status,
    this.details = const [],
    this.requestId,
    this.retryAfterSeconds,
  });

  final String code;
  final String message;
  final int? status;
  final List<ErrorDetail> details;
  final String? requestId;
  final int? retryAfterSeconds;

  bool get isNetwork => code == 'NETWORK_ERROR';
  bool get isServerSide => (status ?? 0) >= 500 || code == 'SERVICE_UNAVAILABLE' || code == 'INTERNAL_ERROR';
  bool get endsSession => sessionEndCodes.contains(code);

  Map<String, dynamic> get firstMeta => details.isEmpty ? const {} : details.first.meta;

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    final requestId = response?.headers.value('x-request-id');
    final data = response?.data;
    if (response != null && data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      final details = <ErrorDetail>[];
      for (final d in (err['details'] as List? ?? const [])) {
        if (d is Map) {
          details.add(ErrorDetail(
            field: d['field'] as String?,
            message: '${d['message'] ?? ''}',
            meta: (d['meta'] as Map?)?.cast<String, dynamic>() ?? const {},
          ));
        }
      }
      return ApiException(
        code: '${err['code'] ?? 'UNKNOWN'}',
        message: '${err['message'] ?? ''}',
        status: response.statusCode,
        details: details,
        requestId: requestId,
        retryAfterSeconds: int.tryParse(response.headers.value('retry-after') ?? ''),
      );
    }
    if (response != null) {
      return ApiException(
        code: (response.statusCode ?? 0) >= 500 ? 'SERVICE_UNAVAILABLE' : 'UNKNOWN',
        status: response.statusCode,
        requestId: requestId,
      );
    }
    return const ApiException(code: 'NETWORK_ERROR');
  }

  @override
  String toString() => 'ApiException($code, status: $status, ref: $requestId)';
}
