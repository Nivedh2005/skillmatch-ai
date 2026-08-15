import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_model.dart';

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, required this.onTap});
  final Job job;
  final VoidCallback onTap;

  Color _matchColor(double score) {
    if (score >= 80) return const Color(0xFF1A5D3A);
    if (score >= 60) return const Color(0xFFF4A62A);
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(job.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  if (job.matchScore != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _matchColor(job.matchScore!).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${job.matchScore!.toStringAsFixed(0)}% Match',
                          style: TextStyle(
                              color: _matchColor(job.matchScore!),
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(job.companyName ?? 'Company not disclosed',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (job.verifiedEmployer) _chip(Icons.verified_rounded, 'Verified', AppColors.primary),
                  _chip(Icons.location_on_outlined, job.locationText ?? 'Location N/A', Colors.grey.shade700),
                  _chip(Icons.currency_rupee_rounded, job.salaryRange, Colors.grey.shade700),
                  if (job.distanceKm != null)
                    _chip(Icons.directions_walk_rounded, '${job.distanceKm!.toStringAsFixed(1)} km', Colors.grey.shade700),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}
