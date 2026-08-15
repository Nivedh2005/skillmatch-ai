import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/network/api_config.dart';
import '../core/storage/secure_storage_service.dart';

class ResumeInfo {
  final int resumeId;
  final String originalFilename;
  final List<String> extractedSkills;
  final List<String> extractedEducation;
  final List<String> extractedExperience;

  ResumeInfo({
    required this.resumeId,
    required this.originalFilename,
    required this.extractedSkills,
    required this.extractedEducation,
    required this.extractedExperience,
  });

  factory ResumeInfo.fromJson(Map<String, dynamic> json) => ResumeInfo(
        resumeId: json['resume_id'],
        originalFilename: json['original_filename'] ?? '',
        extractedSkills: List<String>.from(json['extracted_skills'] ?? []),
        extractedEducation: List<String>.from(json['extracted_education'] ?? []),
        extractedExperience: List<String>.from(json['extracted_experience'] ?? []),
      );
}

class ResumeRepository {
  Future<ResumeInfo?> getResume() async {
    try {
      final res = await ApiClient.instance.get('/resume');
      return ResumeInfo.fromJson(res['data']);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<ResumeInfo> uploadResume(File file) async {
    final token = await SecureStorageService.instance.getAccessToken();
    final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
    });
    try {
      final response = await dio.post(
        '/resume/upload',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return ResumeInfo.fromJson(Map<String, dynamic>.from(response.data['data']));
    } on DioException catch (e) {
      final message = e.response?.data is Map ? e.response?.data['message'] : null;
      throw ApiException(message ?? 'Could not upload resume. Please try again.');
    }
  }

  Future<void> deleteResume() => ApiClient.instance.delete('/resume');
}
