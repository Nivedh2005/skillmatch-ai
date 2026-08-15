class JobWhyMatch {
  final double skillsMatch;
  final double experienceMatch;
  final double educationMatch;
  final double locationMatch;
  final double? distanceKm;

  JobWhyMatch({
    required this.skillsMatch,
    required this.experienceMatch,
    required this.educationMatch,
    required this.locationMatch,
    this.distanceKm,
  });

  factory JobWhyMatch.fromJson(Map<String, dynamic> json) => JobWhyMatch(
        skillsMatch: (json['skills_match'] ?? 0).toDouble(),
        experienceMatch: (json['experience_match'] ?? 0).toDouble(),
        educationMatch: (json['education_match'] ?? 0).toDouble(),
        locationMatch: (json['location_match'] ?? 0).toDouble(),
        distanceKm: json['distance_km'] == null ? null : (json['distance_km']).toDouble(),
      );
}

class Job {
  final int id;
  final String title;
  final String description;
  final String? requiredSkills;
  final String? requiredEducation;
  final double requiredExperienceYears;
  final int? salaryMin;
  final int? salaryMax;
  final String employmentType;
  final String workMode;
  final String? locationText;
  final double? latitude;
  final double? longitude;
  final String status;
  final String? companyName;
  final bool verifiedEmployer;
  final double? matchScore;
  final double? distanceKm;
  final JobWhyMatch? whyThisJob;

  Job({
    required this.id,
    required this.title,
    required this.description,
    this.requiredSkills,
    this.requiredEducation,
    this.requiredExperienceYears = 0,
    this.salaryMin,
    this.salaryMax,
    this.employmentType = 'full_time',
    this.workMode = 'onsite',
    this.locationText,
    this.latitude,
    this.longitude,
    this.status = 'active',
    this.companyName,
    this.verifiedEmployer = false,
    this.matchScore,
    this.distanceKm,
    this.whyThisJob,
  });

  factory Job.fromJson(Map<String, dynamic> json) => Job(
        id: json['id'],
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        requiredSkills: json['required_skills'],
        requiredEducation: json['required_education'],
        requiredExperienceYears: (json['required_experience_years'] ?? 0).toDouble(),
        salaryMin: json['salary_min'],
        salaryMax: json['salary_max'],
        employmentType: json['employment_type'] ?? 'full_time',
        workMode: json['work_mode'] ?? 'onsite',
        locationText: json['location_text'],
        latitude: json['latitude'] == null ? null : (json['latitude']).toDouble(),
        longitude: json['longitude'] == null ? null : (json['longitude']).toDouble(),
        status: json['status'] ?? 'active',
        companyName: json['company_name'],
        verifiedEmployer: json['verified_employer'] ?? false,
        matchScore: json['match_score'] == null ? null : (json['match_score']).toDouble(),
        distanceKm: json['distance_km'] == null ? null : (json['distance_km']).toDouble(),
        whyThisJob: json['why_this_job'] == null ? null : JobWhyMatch.fromJson(json['why_this_job']),
      );

  String get salaryRange {
    if (salaryMin == null && salaryMax == null) return 'Not disclosed';
    if (salaryMin != null && salaryMax != null) return '₹$salaryMin - ₹$salaryMax';
    return '₹${salaryMin ?? salaryMax}';
  }
}
