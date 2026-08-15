import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/safety_repository.dart';

class SafetyPreferencesScreen extends StatefulWidget {
  const SafetyPreferencesScreen({super.key});
  @override
  State<SafetyPreferencesScreen> createState() => _SafetyPreferencesScreenState();
}

class _SafetyPreferencesScreenState extends State<SafetyPreferencesScreen> {
  final _repo = SafetyRepository();
  final _areaController = TextEditingController();
  double _maxDistance = 15;
  bool _verifiedOnly = true;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await _repo.getPreferences();
      setState(() {
        _maxDistance = prefs.maxTravelDistanceKm.toDouble();
        _verifiedOnly = prefs.verifiedEmployersOnly;
        _areaController.text = prefs.preferredWorkArea ?? '';
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _repo.updatePreferences(
        maxTravelDistanceKm: _maxDistance.round(),
        verifiedEmployersOnly: _verifiedOnly,
        preferredWorkArea: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Safety preferences saved')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Safety Preferences')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Verified-employer status is based on document review and is not a '
                            'guarantee of workplace or route safety. Always share your location '
                            'with someone you trust before an in-person interview.',
                            style: TextStyle(fontSize: 12.5, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Maximum travel distance', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('${_maxDistance.round()} km', style: TextStyle(color: Colors.grey.shade600)),
                  Slider(
                    value: _maxDistance,
                    min: 1,
                    max: 100,
                    divisions: 99,
                    label: '${_maxDistance.round()} km',
                    onChanged: (v) => setState(() => _maxDistance = v),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Verified employers only', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Only show jobs from employers we\'ve verified'),
                    value: _verifiedOnly,
                    onChanged: (v) => setState(() => _verifiedOnly = v),
                  ),
                  const SizedBox(height: 12),
                  const Text('Preferred work area (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _areaController,
                    decoration: const InputDecoration(hintText: 'e.g. T. Nagar, Chennai'),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(height: 20, width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('SAVE PREFERENCES'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
