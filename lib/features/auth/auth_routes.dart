import 'package:flutter/material.dart';
import 'screens/phone_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/pin_screen.dart';
import 'screens/home_screen.dart';

class AuthRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const PhoneScreen(),
    '/otp': (context) => const OtpScreen(),
    '/profile': (context) => const ProfileScreen(),
   '/pin': (context) => PinScreen(),
    '/home': (context) => const HomeScreen(),
  };
}