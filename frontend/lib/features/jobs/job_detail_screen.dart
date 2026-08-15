import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_model.dart';
import '../../providers/auth_provider.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.jobId});
  final int jobId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  Job? _job;
  bool _loading = true;
  bool _applying = false;
  bool _saved = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final job = await ref.read(jobRepositoryProvider).getJob(widget.jobId);
      setState(() => _job = job);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _apply() async {
    setState(() => _applying = true);
    try {
      await ref.read(jobRepositoryProvider).applyToJob(widget.jobId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application submitted successfully')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  Future<void> _toggleSave() async {
    final repo = ref.read(jobRepositoryProvider);
    try {
      if (_saved) {
        await repo.unsaveJob(widget.jobId);
      } else {
        await repo.saveJob(widget.jobId);
      }
      setState(() => _saved = !_saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _openMap() async {
    final job = _job;
    if (job?.latitude == null || job?.longitude == null) return;
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${job!.latitude},${job.longitude}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _getDirections() async {
    final job = _job;
    if (job?.latitude == null || job?.longitude == null) return;
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${job!.latitude},${job.longitude}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _job == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Job not found')),
      );
    }

    final job = _job!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        actions: [
          IconButton(
            icon: Icon(_saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: _toggleSave,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(job.companyName ?? 'Company not disclosed',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                if (job.verifiedEmployer)
                  const Chip(avatar: Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                      label: Text('Verified Employer')),
                Chip(label: Text(job.employmentType.replaceAll('_', ' '))),
                Chip(label: Text(job.workMode)),
                Chip(label: Text(job.salaryRange)),
              ]),
              const SizedBox(height: 20),

              if (job.whyThisJob != null) _WhyThisJobCard(why: job.whyThisJob!),

              const SizedBox(height: 20),
              const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              Text(job.description, style: const TextStyle(height: 1.5)),

              if (job.requiredSkills != null && job.requiredSkills!.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Required Skills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Text(job.requiredSkills!),
              ],

              if (job.locationText != null) ...[
                const SizedBox(height: 20),
                const Text('Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Text(job.locationText!),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openMap,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('VIEW MAP'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _getDirections,
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text('GET DIRECTIONS'),
                    ),
                  ),
                ]),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _applying ? null : _apply,
                  child: _applying
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('APPLY NOW'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhyThisJobCard extends StatelessWidget {
  const _WhyThisJobCard({required this.why});
  final JobWhyMatch why;

  Widget _row(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 13))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (value / 100).clamp(0, 1),
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('${value.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('WHY THIS JOB?', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            _row('Skills', why.skillsMatch),
            _row('Experience', why.experienceMatch),
            _row('Education', why.educationMatch),
            _row('Location', why.locationMatch),
          ],
        ),
      ),
    );
  }
}
