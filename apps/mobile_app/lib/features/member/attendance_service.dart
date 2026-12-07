import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'attendance_model.dart';

class AttendanceHistoryResult {
  final List<AttendanceModel> attendance;
  final int totalRecords;
  final int currentPage;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const AttendanceHistoryResult({
    required this.attendance,
    required this.totalRecords,
    required this.currentPage,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });
}

class AttendanceService {
  AttendanceService._();

  static Future<AttendanceHistoryResult> getMyAttendanceHistory({
    int page = 1,
    int limit = 10,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        'attendance/my-history',
        queryParameters: {
          'page': page,
          'limit': limit,
          ...?startDate != null ? {'startDate': startDate} : null,
          ...?endDate != null ? {'endDate': endDate} : null,
        },
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true) {
        throw ApiException(
          message: responseData is Map
              ? responseData['message']?.toString() ??
                  'Unable to fetch attendance history.'
              : 'Invalid attendance response.',
        );
      }

      final data = responseData['data'];

      if (data is! Map) {
        throw ApiException(
          message: 'Invalid attendance data.',
        );
      }

      final attendanceData = data['attendance'];
      final pagination = data['pagination'];

      if (attendanceData is! List || pagination is! Map) {
        throw ApiException(
          message: 'Invalid attendance history format.',
        );
      }

      final records = attendanceData
          .whereType<Map>()
          .map(
            (item) => AttendanceModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();

      return AttendanceHistoryResult(
        attendance: records,
        totalRecords:
            (pagination['totalRecords'] as num?)?.toInt() ?? 0,
        currentPage:
            (pagination['currentPage'] as num?)?.toInt() ?? page,
        totalPages:
            (pagination['totalPages'] as num?)?.toInt() ?? 0,
        hasNextPage: pagination['hasNextPage'] == true,
        hasPreviousPage:
            pagination['hasPreviousPage'] == true,
      );
    } on DioException catch (error) {
      if (error.error is ApiException) {
        throw error.error as ApiException;
      }

      throw ApiException.fromDio(error);
    }
  }
}