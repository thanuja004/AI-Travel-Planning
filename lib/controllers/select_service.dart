import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

Future<List<String>> fetchDestinations(int persons, int budget, int days) async {
  String apiKey = 'AIzaSyAVgIBJiWPE5Rc2thQjkRtnIL0Wxpk0fK0'; // Replace with your actual API key

  // Get current location
  Position position;
  try {
    position = await _getCurrentLocation();
  } catch (e) {
    print("Could not get location: $e");
    position = Position(
      longitude: 0,
      latitude: 0,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
  }

  // Construct prompt for AI
  String prompt = '''
I want to travel from my current location (Lat: ${position.latitude}, Long: ${position.longitude}).
Here are my preferences:
- Budget: ₹$budget
- Number of persons: $persons
- Duration: $days days

Suggest **only the names of destinations** that fit within my budget and travel duration. Provide a list of names without descriptions or extra text and try not to add * at the beginning of a place name.
''';

  var url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey');

  try {
    var response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    print("Response Code: ${response.statusCode}");
    debugPrint("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      String aiResponse = jsonResponse['candidates'][0]['content']['parts'][0]['text'];

      // Split AI response into a list of destinations
      List<String> destinations = aiResponse.split("\n").map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      return destinations;
    } else {
      throw Exception("API Error: ${response.body}");
    }
  } catch (e) {
    print("Error: $e");
    throw Exception("Failed to load destinations");
  }
}

// Helper function to get current location
Future<Position> _getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Check if location services are enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.');
  }

  return await Geolocator.getCurrentPosition();
}
