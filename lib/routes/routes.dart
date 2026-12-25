import 'package:flutter/material.dart';

// all pages
import '../views/insights.dart';
import '../views/mood_page.dart';
import '../views/logs_page.dart';
import '../views/profile.dart';
import '../views/login_page.dart';
import '../views/sign_up_page.dart';
import '../views/forgot_password.dart';

class Routes {
  static const String login = '/login';
  static const String signUp = '/signUp';
  static const String forgotPassword = '/forgotPassword';
  static const String insights = '/insights';
  static const String moodPage = '/moodPage';
  static const String logsPage = '/logsPage';
  static const String profilePage = '/profilePage';

//single map
  static Map<String, WidgetBuilder> routes = {
    login: (context) => LoginPage(),
    signUp: (context) => SignUpPage(),
    forgotPassword: (context) => ForgotPasswordPage(),
    insights: (context) => Insights(),
    moodPage: (context) => MoodPage(),
    logsPage: (context) => const LogsPage(),
    profilePage: (context) => ProfilePage(),
  };
}
