import '../core/network/api_client.dart';
import '../models/job_model.dart';

class JobRepository {
  final _api = ApiClient.instance;

  Future<List<Job>> searchJobs({String? query, String? category, int page = 1}) async {
    final res = await _api.get('/jobs', query: {
      if (query != null && query.isNotEmpty) 'q': query,
      if (category != null) 'category': category,
      'page': page,
    });
    final jobs = (res['data']['jobs'] as List).map((e) => Job.fromJson(e)).toList();
    return jobs;
  }

  Future<Job> getJob(int id) async {
    final res = await _api.get('/jobs/$id');
    return Job.fromJson(res['data']);
  }

  Future<List<Job>> getRecommendations() async {
    final res = await _api.get('/recommendations');
    return (res['data']['recommendations'] as List).map((e) => Job.fromJson(e)).toList();
  }

  Future<List<Job>> refreshRecommendations() async {
    final res = await _api.post('/recommendations/refresh');
    return (res['data']['recommendations'] as List).map((e) => Job.fromJson(e)).toList();
  }

  Future<List<Job>> nearbyJobs({required double lat, required double lng, double radiusKm = 25}) async {
    final res = await _api.get('/jobs/nearby', query: {'lat': lat, 'lng': lng, 'radius_km': radiusKm});
    return (res['data']['jobs'] as List).map((e) => Job.fromJson(e)).toList();
  }

  Future<void> applyToJob(int jobId, {int? resumeId}) async {
    await _api.post('/jobs/$jobId/apply', data: {if (resumeId != null) 'resume_id': resumeId});
  }

  Future<void> saveJob(int jobId) => _api.post('/jobs/$jobId/save');
  Future<void> unsaveJob(int jobId) => _api.delete('/jobs/$jobId/save');

  Future<List<Job>> savedJobs() async {
    final res = await _api.get('/saved-jobs');
    return (res['data']['saved_jobs'] as List).map((e) => Job.fromJson(e)).toList();
  }

  Future<List<Map<String, dynamic>>> myApplications() async {
    final res = await _api.get('/applications');
    return List<Map<String, dynamic>>.from(res['data']['applications']);
  }
}
