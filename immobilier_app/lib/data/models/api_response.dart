import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final T? data;

  @JsonKey(name: 'errors')
  final List<String>? errors;

  @JsonKey(name: 'timestamp')
  final DateTime timestamp;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
    required this.timestamp,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  static ApiResponse<T> successResponse<T>({
    required String message,
    required T data,
  }) {
    return ApiResponse<T>(
      success: true,
      message: message,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  static ApiResponse<T> errorResponse<T>({
    required String message,
    List<String>? errors,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
      errors: errors,
      timestamp: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message)';
  }
}
