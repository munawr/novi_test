import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/patient_provider.dart';
import 'providers/registration_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/patient_list_screen.dart';
import 'screens/patient_registration_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final authProvider = AuthProvider();
            authProvider.initializeAuth();
            return authProvider;
          },
        ),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => RegistrationProvider()),
      ],
      child: MaterialApp(
        title: 'Ayurvedic Patient Management',
        theme: ThemeData(
          primarySwatch: MaterialColor(AppConstants.primaryGreen, <int, Color>{
            50: Color(AppConstants.primaryGreen).withValues(alpha: 0.1),
            100: Color(AppConstants.primaryGreen).withValues(alpha: 0.2),
            200: Color(AppConstants.primaryGreen).withValues(alpha: 0.3),
            300: Color(AppConstants.primaryGreen).withValues(alpha: 0.4),
            400: Color(AppConstants.primaryGreen).withValues(alpha: 0.5),
            500: Color(AppConstants.primaryGreen),
            600: Color(AppConstants.primaryGreen).withValues(alpha: 0.7),
            700: Color(AppConstants.primaryGreen).withValues(alpha: 0.8),
            800: Color(AppConstants.primaryGreen).withValues(alpha: 0.9),
            900: Color(AppConstants.primaryGreen),
          }),
          primaryColor: Color(AppConstants.primaryGreen),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Color(AppConstants.primaryGreen),
            primary: Color(AppConstants.primaryGreen),
          ),
          fontFamily: 'Poppins',
          appBarTheme: AppBarTheme(
            backgroundColor: Color(AppConstants.primaryGreen),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(AppConstants.primaryGreen),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Color(AppConstants.primaryGreen),
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.all(
              Color(AppConstants.primaryGreen),
            ),
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.all(
              Color(AppConstants.primaryGreen),
            ),
          ),
          datePickerTheme: DatePickerThemeData(
            headerBackgroundColor: Color(AppConstants.primaryGreen),
            headerForegroundColor: Colors.white,
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return null;
            }),
            dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return Color(AppConstants.primaryGreen);
              }
              return null;
            }),
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: Colors.white,
            hourMinuteColor: Color(
              AppConstants.primaryGreen,
            ).withValues(alpha: 0.1),
            hourMinuteTextColor: Color(AppConstants.primaryGreen),
            dialHandColor: Color(AppConstants.primaryGreen),
            dialBackgroundColor: Color(
              AppConstants.primaryGreen,
            ).withValues(alpha: 0.1),
          ),
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const PatientListScreen(),
          '/patient_registration': (context) => const RegisterScreen(),
        },
      ),
    );
  }
}
