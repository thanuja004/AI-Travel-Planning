import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_app/views/splash_screen.dart';
// import 'package:travel_app/views/select_screen.dart';
// import 'views/travel_screen.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: 'https://hlwglckfvfiukrxkbwxf.supabase.co', anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhsd2dsY2tmdmZpdWtyeGtid3hmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDMzMTc1MzAsImV4cCI6MjA1ODg5MzUzMH0.8BDwAQS5cnojNafPIsZrVeyAEeFKarmbsVQ2M21dI9c');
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
