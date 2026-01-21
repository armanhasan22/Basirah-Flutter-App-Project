import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/namaj_time_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/tasbih_screen.dart';
import 'screens/allah_names_screen.dart';
import 'screens/profile_screen.dart';

import 'screens/tracker_screen.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://luwfszekqipqcnogvywt.supabase.co',
    anonKey: 'sb_publishable_XC3KnSnQPD6J1qH8hJJq-A_S-DZngpA',
  );
  runApp(IslamicApp());
}

class IslamicApp extends StatelessWidget {
  const IslamicApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basirah Islamic Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        brightness: Brightness.light,
        primaryColor: Color(0xFF5E8B7E),
        scaffoldBackgroundColor: Color(0xFFF7F4EB),
        colorScheme: ColorScheme.light(
          primary: Color(0xFF5E8B7E),
          secondary: Color(0xFFA7C4BC),
          surface: Colors.white,
          onPrimary: Colors.white,
          onSurface: Color(0xFF2D3E3A),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/home': (context) => HomeScreen(),
        '/namaj': (context) => NamajTimeScreen(),
        '/qibla': (context) => QiblaDirectionScreen(),
        '/tasbih': (context) => TasbihCounterScreen(),
        '/names': (context) => AllahNamesScreen(),
        '/profile': (context) => ProfileScreen(),
        '/tracker': (context) => TrackerScreen(),
      },
    );
  }
}
