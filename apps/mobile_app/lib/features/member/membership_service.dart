
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'membership_model.dart';

class MembershipService {
  MembershipService._();

  // Fetch logged-in member's memberships.
  static Future<List<MembershipModel>> getMyMemberships({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        'memberships',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw ApiException(
          message: 'Invalid membership response.',
        );
      }

      if (responseData['success'] != true) {
        throw ApiException(
          message: responseData['message']?.toString() ??
              'Unable to fetch memberships.',
        );
      }

      final data = responseData['data'];

      if (data is! List) {
        throw ApiException(
          message: 'Invalid membership data.',
        );
      }

      return data
          .whereType<Map>()
          .map(
            (item) => MembershipModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (error) {
      if (error.error is ApiException) {
        throw error.error as ApiException;
      }

      throw ApiException.fromDio(error);
    }
  }

  // Generate a fresh QR for the logged-in member.
  static Future<MemberQrModel> generateMyQr() async {
    try {
      final response = await ApiClient.dio.post(
        'members/my-qr',
      );

      final responseData = response.data;

      if (responseData is! Map) {
        throw ApiException(
          message: 'Invalid QR response.',
        );
      }

      if (responseData['success'] != true) {
        throw ApiException(
          message: responseData['message']?.toString() ??
              'Unable to generate QR code.',
        );
      }

      final data = responseData['data'];

      if (data is! Map) {
        throw ApiException(
          message: 'Invalid QR data.',
        );
      }

      return MemberQrModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } on DioException catch (error) {
      if (error.error is ApiException) {
        throw error.error as ApiException;
      }

      throw ApiException.fromDio(error);
    }
  }
}

// Digital membership QR response model.
class MemberQrModel {
  final String memberId;
  final String qrToken;
  final String qrCodeDataUrl;
  final DateTime qrTokenExpiresAt;

  const MemberQrModel({
    required this.memberId,
    required this.qrToken,
    required this.qrCodeDataUrl,
    required this.qrTokenExpiresAt,
  });

  factory MemberQrModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MemberQrModel(
      memberId: json['memberId']?.toString() ?? '',
      qrToken: json['qrToken']?.toString() ?? '',
      qrCodeDataUrl: json['qrCodeDataUrl']?.toString() ?? '',
      qrTokenExpiresAt: DateTime.parse(
        json['qrTokenExpiresAt'].toString(),
      ),
    );
  }
}
