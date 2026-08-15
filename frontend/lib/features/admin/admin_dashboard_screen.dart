import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/admin_provider.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _employers = [];
  List<Map<String, dynamic>> _flaggedJobs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(adminRepositoryProvider);
      final stats = await repo.dashboardStats();
      final employers = await repo.employers();
      final flagged = await repo.jobsForReview(reviewStatus: 'requires_review');
      setState(() {
        _stats = stats;
        _employers = employers;
        _flaggedJobs = flagged;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify(int employerId, String status) async {
    try {
      await ref.read(adminRepositoryProvider).verifyEmployer(employerId, status);
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _reviewJob(int jobId, String reviewStatus) async {
    try {
      await ref.read(adminRepositoryProvider).reviewJob(jobId, reviewStatus: reviewStatus);
      _load();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
        bottom: TabBar(controller: _tabController, tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Employers'),
          Tab(text: 'Flagged Jobs'),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : TabBarView(
                  controller: _tabController,
                  children: [_overviewTab(), _employersTab(), _flaggedJobsTab()],
                ),
    );
  }

  Widget _overviewTab() {
    final s = _stats ?? {};
    final tiles = [
      ('Total Users', s['total_users']),
      ('Employers', s['total_employers']),
      ('Total Jobs', s['total_jobs']),
      ('Applications', s['total_applications']),
      ('Suspicious Jobs', s['suspicious_jobs']),
      ('Open Fraud Reports', s['open_fraud_reports']),
    ];
    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: tiles.map((t) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${t.$2 ?? 0}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(t.$1, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _employersTab() {
    if (_employers.isEmpty) return const Center(child: Text('No employers found.'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _employers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final e = _employers[i];
        return Card(
          child: ListTile(
            title: Text(e['company_name'] ?? 'Unnamed company'),
            subtitle: Text('Status: ${e['verification_status']}'),
            trailing: e['verification_status'] == 'pending'
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                      onPressed: () => _verify(e['id'], 'verified'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel_rounded, color: AppColors.danger),
                      onPressed: () => _verify(e['id'], 'rejected'),
                    ),
                  ])
                : null,
          ),
        );
      },
    );
  }

  Widget _flaggedJobsTab() {
    if (_flaggedJobs.isEmpty) return const Center(child: Text('No jobs currently need review.'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _flaggedJobs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final j = _flaggedJobs[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(j['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Risk review status: ${j['review_status']}', style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 8),
                Row(children: [
                  TextButton(onPressed: () => _reviewJob(j['id'], 'genuine'), child: const Text('Approve')),
                  TextButton(
                    onPressed: () => _reviewJob(j['id'], 'suspicious'),
                    child: const Text('Mark Suspicious', style: TextStyle(color: AppColors.danger)),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}
