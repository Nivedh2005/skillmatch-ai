import '../core/network/api_client.dart';
import '../models/job_model.dart';

class EmployerRepository {
  final _api = ApiClient.instance;

  Future<List<Job>> myJobs() async {
    final res = await _api.get('/employer/jobs');
    return (res['data']['jobs'] as List).map((e) => Job.fromJson(e)).toList();
  }

  Future<List<Map<String, dynamic>>> applications() async {
    final res = await _api.get('/employer/applications');
    return List<Map<String, dynamic>>.from(res['data']['applications']);
  }

  Future<Map<String, dynamic>> postJob(Map<String, dynamic> body) async {
    final res = await _api.post('/jobs', data: body);
    return Map<String, dynamic>.from(res['data']);
  }
}
