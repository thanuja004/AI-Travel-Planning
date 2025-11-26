import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_app/views/splash_screen.dart';
// import 'package:travel_app/views/select_screen.dart';
// import 'views/travel_screen.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: 'https://yzoeaqiuweogiovkrayj.supabase.co', anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl6b2VhcWl1d2VvZ2lvdmtyYXlqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDMzOTc5MjYsImV4cCI6MjA1ODk3MzkyNn0.DuTVKeCymvPdTIDqLWXP2HFL94xsEBylRnty65PPX3w');
  runApp(TravelApp());
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SplashScreen(),
    );
  }
}
