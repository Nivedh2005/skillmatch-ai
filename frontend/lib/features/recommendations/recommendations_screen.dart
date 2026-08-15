import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../models/job_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/job_card.dart';
import '../jobs/job_detail_screen.dart';

class RecommendationsScreen extends ConsumerStatefulWidget {
  const RecommendationsScreen({super.key});
  @override
  ConsumerState<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends ConsumerState<RecommendationsScreen> {
  List<Job> _jobs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(jobRepositoryProvider);
      final jobs = refresh ? await repo.refreshRecommendations() : await repo.getRecommendations();
      setState(() => _jobs = jobs);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Recommendations'),
        automaticallyImplyLeading: false,
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: () => _load(refresh: true))],
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _jobs.isEmpty
                    ? ListView(children: const [
                        Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'No recommendations yet. Complete your profile and skills to get AI-matched jobs.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _jobs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final job = _jobs[i];
                          return JobCard(
                            job: job,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => JobDetailScreen(jobId: job.id)),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
