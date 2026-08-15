import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

const _statusOrder = ['applied', 'viewed', 'shortlisted', 'interview', 'selected'];

class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});
  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen> {
  List<Map<String, dynamic>> _apps = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final apps = await ref.read(jobRepositoryProvider).myApplications();
      setState(() => _apps = apps);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'selected':
        return AppColors.primary;
      case 'rejected':
      case 'withdrawn':
        return AppColors.danger;
      case 'interview':
      case 'shortlisted':
        return AppColors.accent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Applications'), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _apps.isEmpty
                    ? ListView(children: const [
                        Padding(padding: EdgeInsets.all(32), child: Text('No applications yet.', textAlign: TextAlign.center)),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _apps.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final app = _apps[i];
                          final status = app['status'] as String;
                          final progressIndex = _statusOrder.indexOf(status);
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(app['job_title'] ?? 'Job', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _statusColor(status).withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(status.toUpperCase(),
                                            style: TextStyle(color: _statusColor(status), fontSize: 11, fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                  if (progressIndex >= 0) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: List.generate(_statusOrder.length, (i) {
                                        final active = i <= progressIndex;
                                        return Expanded(
                                          child: Container(
                                            height: 4,
                                            margin: EdgeInsets.only(right: i == _statusOrder.length - 1 ? 0 : 4),
                                            decoration: BoxDecoration(
                                              color: active ? AppColors.primary : Colors.grey.shade200,
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
