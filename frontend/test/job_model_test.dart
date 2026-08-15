import 'package:flutter_test/flutter_test.dart';
import 'package:skillmatch_ai/models/job_model.dart';

void main() {
  group('Job.fromJson', () {
    test('parses a full job payload including why_this_job', () {
      final json = {
        'id': 1,
        'title': 'Junior Flutter Developer',
        'description': 'Build mobile features.',
        'required_skills': 'Flutter, Dart',
        'required_experience_years': 0.5,
        'salary_min': 22000,
        'salary_max': 32000,
        'employment_type': 'full_time',
        'work_mode': 'onsite',
        'location_text': 'Chennai, Tamil Nadu',
        'latitude': 13.085,
        'longitude': 80.2101,
        'status': 'active',
        'company_name': 'Demo Tech Solutions',
        'verified_employer': true,
        'match_score': 87.5,
        'why_this_job': {
          'skills_match': 90.0,
          'experience_match': 80.0,
          'education_match': 70.0,
          'location_match': 95.0,
          'distance_km': 4.2,
        },
      };

      final job = Job.fromJson(json);

      expect(job.id, 1);
      expect(job.title, 'Junior Flutter Developer');
      expect(job.verifiedEmployer, true);
      expect(job.matchScore, 87.5);
      expect(job.salaryRange, '₹22000 - ₹32000');
      expect(job.whyThisJob?.skillsMatch, 90.0);
      expect(job.whyThisJob?.distanceKm, 4.2);
    });

    test('handles missing optional fields gracefully', () {
      final job = Job.fromJson({'id': 2, 'title': 'Data Entry', 'description': 'desc'});

      expect(job.matchScore, isNull);
      expect(job.whyThisJob, isNull);
      expect(job.salaryRange, 'Not disclosed');
      expect(job.verifiedEmployer, false);
    });
  });
}
