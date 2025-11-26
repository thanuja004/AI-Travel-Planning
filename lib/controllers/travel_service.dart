import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

Future<String> fetchTravelDetails(String destination, int persons, double budget) async {
  String apiKey = 'AIzaSyAVgIBJiWPE5Rc2thQjkRtnIL0Wxpk0fK0'; // Replace with your actual API key

  // Get current date and time
  DateTime now = DateTime.now();
  String formattedDate = DateFormat('yyyy-MM-dd').format(now);
  String formattedTime = DateFormat('HH:mm:ss').format(now);

  // Get current location
  Position position;
  try {
    position = await _getCurrentLocation();
  } catch (e) {
    print("Could not get location: $e");
    position = Position(
        longitude: 0,
        latitude: 0,
        timestamp: now,
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0
    );
  }

  String prompt = '''
I am planning a trip from my current location (Lat: ${position.latitude}, Long: ${position.longitude}) to $destination for $persons persons.
Current date and time: $formattedDate $formattedTime

Provide:
- An image url of $destination
- Expected weather in $destination based on the season for my planned visit
- Estimated travel cost is $budget per person
- Transportation options (flight, train details & road distance) from my approximate location
- Available hotel names with links and  price range
- Local attractions with links and food recommendations
- Best time to visit $destination
'''
  ;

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
      return jsonResponse['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception("API Error: ${response.body}");
    }
  } catch (e) {
    print("Error: $e");
    throw Exception("Failed to load data");
  }
}

// Helper function to get current location
Future<Position> _getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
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