import 'package:flutter/material.dart';
import 'package:travel_app/controllers/supabase_functions.dart';
import 'package:travel_app/views/saved_page.dart';
import 'package:travel_app/views/travel_screen.dart';
import 'package:travel_app/views/wish_list_page.dart';
import '../controllers/select_service.dart';
import 'get_started.dart';

class SelectScreen extends StatefulWidget {
  const SelectScreen({super.key});

  @override
  _SelectScreenState createState() => _SelectScreenState();
}

class _SelectScreenState extends State<SelectScreen> {
  double budget = 5000; // Default budget
  int persons = 2; // Default number of persons
  int days = 3; // Default number of days
  bool isLoading = false;
  List<String> destinations = [];

  void _fetchDestinations() async {
    setState(() {
      isLoading = true;
      destinations = [];
    });

    try {
      List<String> response = await fetchDestinations(
        persons,
        budget.toInt(),
        days,
      );
      setState(() {
        destinations = response;
      });
    } catch (e) {
      setState(() {
        destinations = ["Failed to fetch destinations: $e"];
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // This removes the back button
        title: Text(
          "Hi ${getCurrentUserName()}",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.deepPurple, // Added color to match theme
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.deepPurple),
            onPressed: () async {
              await signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => GetStartedPage()),
                    (Route<dynamic> route) => false, // This clears all existing routes
              );
            },
          ),
        ],
        elevation: 0, // Optional: remove shadow
        backgroundColor: Colors.transparent, // Optional: match your theme
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              const Text(
                "Find Your Destination",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
              const SizedBox(height: 10),

              // App Description
              const Text(
                "This app uses AI to help you find the perfect travel destinations based on your preferences.",
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),

              // Wishlist and Saved places
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => const WishListPage(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;
                            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                            return SlideTransition(
                              position: animation.drive(tween),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 500),
                        ),
                      );
                    },
                    icon: const Icon(Icons.favorite, color: Colors.white),
                    label: const Text(
                      "Wishlist",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 30),
                      elevation: 8,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => const SavedPlacesPage(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;
                            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                            return SlideTransition(
                              position: animation.drive(tween),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          transitionDuration: const Duration(milliseconds: 500),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bookmark, color: Colors.white),
                    label: const Text(
                      "Saved Places",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 20, horizontal: 30),
                      elevation: 8,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              // Preferences Section Title
              const Text(
                "Set Your Filters",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Budget Slider
              _buildSlider(
                title: "Budget",
                value: budget,
                min: 1000,
                max: 50000,
                divisions: 10,
                unit: "₹",
                onChanged: (val) => setState(() => budget = val),
                icon: Icons.monetization_on,
              ),

              // Persons Slider
              _buildSlider(
                title: "Number of Persons",
                value: persons.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                unit: "persons",
                onChanged: (val) => setState(() => persons = val.toInt()),
                icon: Icons.group,
              ),

              // Days Slider
              _buildSlider(
                title: "Number of Days",
                value: days.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                unit: "days",
                onChanged: (val) => setState(() => days = val.toInt()),
                icon: Icons.calendar_today,
              ),

              const SizedBox(height: 20),

              // Custom Find Destinations Button
              InkWell(
                onTap: isLoading ? null : _fetchDestinations,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      "Find Destinations",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Enhanced Destination List
              if (destinations.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(left: 10, bottom: 10),
                  child: Text(
                    "Recommended Destinations",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              destinations.isEmpty
                  ? const Center(
                child: Text(
                  "Adjust settings and tap 'Find Destinations'",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              )
                  : SizedBox(
                height: 200, // Define a fixed height for the ListView
                child: ListView.builder(
                  itemCount: destinations.length,
                  itemBuilder: (context, index) => Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 10,
                    ),
                    child: ListTile(
                      onTap: () {
                        if (!destinations[index].contains("Given") ||
                            destinations[index].contains("Based")) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TravelScreen(
                                destination: destinations[index],
                                persons: persons,
                                budget: budget.toInt(),
                              ),
                            ),
                          );
                        }
                      },
                      leading: const Icon(
                        Icons.place,
                        color: Colors.blue,
                      ),
                      title: Text(
                        destinations[index].startsWith('*')
                            ? destinations[index].replaceFirst('*', '')
                            : destinations[index],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required Function(double) onChanged,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) Icon(icon, color: Colors.blue),
            const SizedBox(width: 10),
            Text(
              "$title: ${value.toInt()} $unit",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.toInt().toString(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}