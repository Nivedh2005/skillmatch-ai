import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../resume/resume_screen.dart';
import '../saved_jobs/saved_jobs_screen.dart';
import '../safety/safety_preferences_screen.dart';
import '../notifications/notifications_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = ref.read(languageProvider);
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choose language / மொழியைத் தேர்ந்தெடுக்கவும்'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'en'),
            child: Row(children: [
              if (current == 'en') const Icon(Icons.check, size: 18),
              const SizedBox(width: 8),
              const Text('English'),
            ]),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'ta'),
            child: Row(children: [
              if (current == 'ta') const Icon(Icons.check, size: 18),
              const SizedBox(width: 8),
              const Text('தமிழ் (Tamil)'),
            ]),
          ),
        ],
      ),
    );
    if (selected != null) {
      await ref.read(languageProvider.notifier).setLanguage(selected);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final lang = ref.watch(languageProvider);
    final s = AppStrings(lang);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('profile')), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CircleAvatar(
              radius: 36,
              child: Text(
                (user?.fullName?.isNotEmpty == true ? user!.fullName![0] : '?').toUpperCase(),
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(height: 12),
            Text(user?.fullName ?? s.t('complete_profile'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(user != null ? '+91 ${user.mobileNumber}' : '', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(s.t('resume')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ResumeScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_outline_rounded),
              title: Text(s.t('saved_jobs')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SavedJobsScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(s.t('safety_preferences')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const SafetyPreferencesScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.language_outlined),
              title: Text(s.t('language')),
              subtitle: Text(lang == 'ta' ? 'தமிழ்' : 'English'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickLanguage(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(s.t('notifications')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            ),
            const Divider(height: 32),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: Text(s.t('logout'), style: const TextStyle(color: Colors.red)),
              onTap: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.mobileEntry, (r) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
