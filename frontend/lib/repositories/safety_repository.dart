import '../core/network/api_client.dart';

class SafetyPreferences {
  final int maxTravelDistanceKm;
  final bool verifiedEmployersOnly;
  final String? preferredWorkArea;

  SafetyPreferences({
    required this.maxTravelDistanceKm,
    required this.verifiedEmployersOnly,
    this.preferredWorkArea,
  });

  factory SafetyPreferences.fromJson(Map<String, dynamic> json) => SafetyPreferences(
        maxTravelDistanceKm: json['max_travel_distance_km'] ?? 15,
        verifiedEmployersOnly: json['verified_employers_only'] ?? true,
        preferredWorkArea: json['preferred_work_area'],
      );
}

class SafetyRepository {
  Future<SafetyPreferences> getPreferences() async {
    final res = await ApiClient.instance.get('/safety/preferences');
    return SafetyPreferences.fromJson(res['data']);
  }

  Future<void> updatePreferences({
    required int maxTravelDistanceKm,
    required bool verifiedEmployersOnly,
    String? preferredWorkArea,
  }) {
    return ApiClient.instance.put('/safety/preferences', data: {
      'max_travel_distance_km': maxTravelDistanceKm,
      'verified_employers_only': verifiedEmployersOnly,
      'preferred_work_area': preferredWorkArea,
    });
  }
}
