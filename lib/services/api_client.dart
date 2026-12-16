import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiResponse<T> {
  final T? data;
  final ApiError? error;

  ApiResponse.success(this.data) : error = null;
  ApiResponse.error(this.error) : data = null;

  bool get isSuccess => data != null;
  bool get isError => error != null;
}

class ApiError {
  final String code;
  final String message;
  final Map<String, dynamic>? extra;

  ApiError({
    required this.code,
    required this.message,
    this.extra,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      code: json['code'] as String? ?? 'UNKNOWN_ERROR',
      message: json['message'] as String? ?? 'An error occurred',
      extra: json,
    );
  }
}

typedef JsonParse<T> = T Function(Map<String, dynamic>);

class PaginatedResult<T> {
  final List<T> data;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  PaginatedResult({
    required this.data,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });
}

class ApiClient {
  final String baseUrl;
  final String Function() _tokenProvider;
  final void Function()? _onUnauthenticated;

  ApiClient({
    required this.baseUrl,
    required String Function() tokenProvider,
    void Function()? onUnauthenticated,
  })  : _tokenProvider = tokenProvider,
        _onUnauthenticated = onUnauthenticated;

  String get _token => _tokenProvider();

  Map<String, String> _buildHeaders({
    bool includeAuth = true,
  }) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (includeAuth && _token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<http.Response> _makeRequest(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    required Map<String, String> headers,
    http.MultipartRequest? multipart,
  }) async {
    if (multipart != null) {
      multipart.headers.addAll(headers);
      final streamed = await multipart.send();
      return await http.Response.fromStream(streamed);
    }

    final encodedBody = body != null ? jsonEncode(body) : null;

    Future<http.Response> send() {
      switch (method) {
        case 'GET':
          return http.get(uri, headers: headers);
        case 'POST':
          return http.post(uri, headers: headers, body: encodedBody);
        case 'PUT':
          return http.put(uri, headers: headers, body: encodedBody);
        case 'PATCH':
          return http.patch(uri, headers: headers, body: encodedBody);
        case 'DELETE':
          return http.delete(uri, headers: headers, body: encodedBody);
        default:
          throw ApiException(
            ApiError(
                code: 'METHOD_NOT_SUPPORTED',
                message: 'Method $method not supported'),
          );
      }
    }

    // Never let a stalled connection hang the UI forever — but be generous:
    // slow mobile networks (and emulators) can take well over 20s just to
    // finish the TLS handshake before the request is even sent.
    final response = await send().timeout(
      const Duration(seconds: 45),
      onTimeout: () => throw http.ClientException('Request timed out', uri),
    );

    if (kDebugMode) {
      debugPrint('[API] $method $uri -> ${response.statusCode}');
      debugPrint('[API] body: ${response.body}');
    }

    if (response.statusCode == 401) {
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final code = json['error']?['code'] as String?;
        if (code == 'UNAUTHENTICATED' || code == 'TOKEN_EXPIRED') {
          _onUnauthenticated?.call();
        }
      } catch (_) {}
    }

    return response;
  }

   Future<ApiResponse<T>> getTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    Map<String, String>? queryParams,
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'GET',
        uri.replace(queryParameters: queryParams),
        headers: headers,
      );
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<PaginatedResult<T>>> getPaginatedTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) itemParser, {
    Map<String, String>? queryParams,
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'GET',
        uri.replace(queryParameters: queryParams),
        headers: headers,
      );
      final result = _processPaginatedResponse<T>(response, itemParser);
      return ApiResponse.success(result);
    } catch (e) {
      return _handleError<PaginatedResult<T>>(e);
    }
  }

  Future<ApiResponse<T>> postTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    Map<String, dynamic>? body,
    bool auth = true,
    http.MultipartRequest? multipart,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'POST',
        uri,
        body: body,
        headers: headers,
        multipart: multipart,
      );
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  /// A single-file multipart POST — the shared plumbing behind every upload
  /// endpoint (avatar, ID document, challenge media, marketplace images).
  /// [fieldName] must match what the server's `$_FILES[...]` reads.
  Future<ApiResponse<T>> uploadTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    required String fieldName,
    required File file,
    Map<String, String>? fields,
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final multipart = http.MultipartRequest('POST', uri);
      if (fields != null) multipart.fields.addAll(fields);
      multipart.files.add(await http.MultipartFile.fromPath(fieldName, file.path));
      final response = await _makeRequest('POST', uri, headers: headers, multipart: multipart);
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> patchTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'PATCH',
        uri,
        body: body,
        headers: headers,
      );
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> putTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'PUT',
        uri,
        body: body,
        headers: headers,
      );
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> deleteTyped<T>(
    String path,
    T Function(Map<String, dynamic> json) parser, {
    bool auth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = auth ? _buildHeaders(includeAuth: true) : _buildHeaders(includeAuth: false);
      final response = await _makeRequest(
        'DELETE',
        uri,
        headers: headers,
      );
      return _processResponse<T>(response, parser);
    } catch (e) {
      return _handleError<T>(e);
    }
  }

  ApiResponse<T> _processResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic> json)? parser,
  ) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json.containsKey('error')) {
      final error = ApiError.fromJson(json['error'] as Map<String, dynamic>);
      return ApiResponse.error(error);
    }

    if (parser != null) {
      final data = json['data'];
      if (data is Map<String, dynamic>) {
        return ApiResponse.success(parser(data));
      } else if (data is T) {
        return ApiResponse.success(data);
      }
      return ApiResponse.success(null);
    }

    return ApiResponse.success(null);
  }

  PaginatedResult<T> _processPaginatedResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic> json) itemParser,
  ) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json.containsKey('error')) {
      final error = ApiError.fromJson(json['error'] as Map<String, dynamic>);
      throw ApiException(error);
    }

    final data = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};

    final items = data
        .map((e) => itemParser(e as Map<String, dynamic>))
        .toList()
        .cast<T>();

    final page = meta['page'] as int? ?? 1;
    final perPage = meta['perPage'] as int? ?? meta['limit'] as int? ?? 10;
    final total = meta['total'] as int? ?? items.length;
    final totalPages = meta['totalPages'] as int? ??
        (perPage > 0 ? (total / perPage).ceil() : 0);

    return PaginatedResult<T>(
      data: items,
      page: page,
      perPage: perPage,
      total: total,
      hasMore: items.length >= perPage && page < totalPages,
    );
  }

  ApiResponse<T> _handleError<T>(dynamic error) {
    if (kDebugMode) {
      debugPrint('[API] _handleError: $error');
    }
    if (error is ApiException) {
      return ApiResponse.error(error.error);
    }
    if (error is http.ClientException && error.message.contains('timed out')) {
      return ApiResponse.error(ApiError(
        code: 'TIMEOUT',
        message: 'The server is taking too long to respond. Your connection may be slow — please try again.',
      ));
    }
    if (error is http.ClientException) {
      return ApiResponse.error(ApiError(
        code: 'NETWORK_ERROR',
        message: 'Could not reach the server. Please check your connection.',
      ));
    }
    return ApiResponse.error(ApiError(
      code: 'UNKNOWN_ERROR',
      message: 'An unexpected error occurred.',
    ));
  }
}

class ApiException implements Exception {
  final ApiError error;
  ApiException(this.error);

  @override
  String toString() => 'ApiException: ${error.code} - ${error.message}';
}
