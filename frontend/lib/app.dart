import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/authentication/mobile_entry_screen.dart';
import 'features/authentication/otp_verify_screen.dart';
import 'features/home/home_screen.dart';
import 'features/employer/employer_dashboard_screen.dart';
import 'features/admin/admin_dashboard_screen.dart';

class SkillMatchApp extends StatelessWidget {
  const SkillMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillMatch AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      supportedLocales: const [Locale('en'), Locale('ta')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case AppRoutes.onboarding:
            return MaterialPageRoute(builder: (_) => const OnboardingScreen());
          case AppRoutes.mobileEntry:
            return MaterialPageRoute(builder: (_) => const MobileEntryScreen());
          case AppRoutes.otpVerify:
            final args = settings.arguments as Map<String, dynamic>? ?? {};
            return MaterialPageRoute(
              builder: (_) => OtpVerifyScreen(
                mobile: args['mobile'] as String? ?? '',
                role: args['role'] as String? ?? 'job_seeker',
              ),
            );
          case AppRoutes.home:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case AppRoutes.employerHome:
            return MaterialPageRoute(builder: (_) => const EmployerDashboardScreen());
          case AppRoutes.adminHome:
            return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
