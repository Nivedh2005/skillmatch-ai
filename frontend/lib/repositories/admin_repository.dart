import '../core/network/api_client.dart';

class AdminRepository {
  final _api = ApiClient.instance;

  Future<Map<String, dynamic>> dashboardStats() async {
    final res = await _api.get('/admin/dashboard');
    return Map<String, dynamic>.from(res['data']);
  }

  Future<List<Map<String, dynamic>>> employers() async {
    final res = await _api.get('/admin/employers');
    return List<Map<String, dynamic>>.from(res['data']['employers']);
  }

  Future<void> verifyEmployer(int employerId, String status) async {
    await _api.put('/admin/employers/$employerId/verify', data: {'status': status});
  }

  Future<List<Map<String, dynamic>>> jobsForReview({String? reviewStatus}) async {
    final res = await _api.get('/admin/jobs', query: reviewStatus != null ? {'review_status': reviewStatus} : null);
    return List<Map<String, dynamic>>.from(res['data']['jobs']);
  }

  Future<void> reviewJob(int jobId, {String? reviewStatus, String? status}) async {
    await _api.put('/admin/jobs/$jobId/review', data: {
      if (reviewStatus != null) 'review_status': reviewStatus,
      if (status != null) 'status': status,
    });
  }
}
