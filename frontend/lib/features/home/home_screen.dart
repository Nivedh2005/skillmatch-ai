import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../jobs/job_list_screen.dart';
import '../recommendations/recommendations_screen.dart';
import '../applications/applications_screen.dart';
import '../profile/profile_screen.dart';
import '../chatbot/chatbot_screen.dart';
import '../employer/employer_dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authControllerProvider).user?.primaryRole ?? 'job_seeker';

    if (role == 'admin') {
      return const AdminDashboardScreen();
    }
    if (role == 'employer') {
      return const EmployerDashboardScreen();
    }

    // Default: job seeker experience
    const screens = [
      JobListScreen(),
      RecommendationsScreen(),
      ApplicationsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
        child: const Icon(Icons.smart_toy_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Jobs'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_rounded), label: 'For You'),
          NavigationDestination(icon: Icon(Icons.assignment_turned_in_rounded), label: 'Applications'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
