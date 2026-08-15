class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const mobileEntry = '/auth/mobile';
  static const otpVerify = '/auth/otp';
  static const home = '/home';
  static const employerHome = '/employer/home';
  static const adminHome = '/admin/home';
  static const jobDetail = '/jobs/detail';
  static const profile = '/profile';
  static const applications = '/applications';
  static const savedJobs = '/saved-jobs';
  static const recommendations = '/recommendations';
  static const chatbot = '/chatbot';

  /// Returns the correct landing route for a signed-in user's primary role.
  static String homeForRole(String role) {
    switch (role) {
      case 'employer':
        return employerHome;
      case 'admin':
        return adminHome;
      default:
        return home;
    }
  }
}
