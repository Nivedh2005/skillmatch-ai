import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_model.dart';
import '../../providers/employer_provider.dart';
import 'post_job_screen.dart';

class EmployerDashboardScreen extends ConsumerStatefulWidget {
  const EmployerDashboardScreen({super.key});
  @override
  ConsumerState<EmployerDashboardScreen> createState() => _EmployerDashboardScreenState();
}

class _EmployerDashboardScreenState extends ConsumerState<EmployerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<Job> _jobs = [];
  List<Map<String, dynamic>> _applications = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(employerRepositoryProvider);
      final jobs = await repo.myJobs();
      final apps = await repo.applications();
      setState(() {
        _jobs = jobs;
        _applications = apps;
      });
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
        title: const Text('Employer Dashboard'),
        automaticallyImplyLeading: false,
        bottom: TabBar(controller: _tabController, tabs: const [
          Tab(text: 'Posted Jobs'),
          Tab(text: 'Applications'),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final posted = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const PostJobScreen()),
          );
          if (posted == true) _load();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post Job'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _jobs.isEmpty
                        ? const Center(child: Text('No jobs posted yet.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _jobs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final job = _jobs[i];
                              return Card(
                                child: ListTile(
                                  title: Text(job.title),
                                  subtitle: Text('${job.employmentType} • ${job.locationText ?? "N/A"}'),
                                  trailing: Chip(
                                    label: Text(job.status),
                                    backgroundColor: job.status == 'active'
                                        ? AppColors.primary.withOpacity(0.1)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                              );
                            },
                          ),
                    _applications.isEmpty
                        ? const Center(child: Text('No applications received yet.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _applications.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final app = _applications[i];
                              return Card(
                                child: ListTile(
                                  title: Text(app['job_title'] ?? 'Job'),
                                  subtitle: Text('Applicant #${app['applicant_user_id']}'),
                                  trailing: Chip(label: Text(app['status'] ?? '')),
                                ),
                              );
                            },
                          ),
                  ],
                ),
    );
  }
}
