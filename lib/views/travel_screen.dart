import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:geolocator/geolocator.dart';
import 'package:travel_app/controllers/supabase_functions.dart';
import 'package:travel_app/models/saved_models.dart';
import 'package:travel_app/models/wish_list_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lining_drawer/lining_drawer.dart';
import 'package:travel_app/controllers/travel_service.dart';

class TravelScreen extends StatefulWidget {
  final String destination;
  final int persons;
  final int budget;
  const TravelScreen({
    super.key,
    required this.destination,
    required this.persons,
    required this.budget,
  });

  @override
  _TravelScreenState createState() => _TravelScreenState();
}

class _TravelScreenState extends State<TravelScreen> {
  String travelData = "";
  bool isLoading = true;
  Map<String, String> parsedData = {};
  final LiningDrawerController _controller = LiningDrawerController();
  late String destination;
  late int persons;
  late double budget;
  Position? currentPosition;

  @override
  void initState() {
    super.initState();
    destination = widget.destination;
    persons = widget.persons;
    budget = widget.budget.toDouble();
    _fetchTravelDetails();
  }

  Future<void> _fetchTravelDetails() async {
    setState(() {
      isLoading = true;
    });

    try {
      currentPosition = await _getCurrentLocation();
    } catch (e) {
      print("Could not get location: $e");
    }

    fetchTravelDetails(destination, persons, budget)
        .then((data) {
          setState(() {
            travelData = data;
            parsedData = parseResponseData(data);
            isLoading = false;
          });
        })
        .catchError((error) {
          setState(() {
            travelData = "Error loading data: $error";
            isLoading = false;
          });
        });
  }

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
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  Map<String, String> parseResponseData(String data) {
    Map<String, String> result = {};
    final sections = {
      'weather': RegExp(r'Weather in .*?(?=\*\*\d)', dotAll: true),
      'costs': RegExp(r'Estimated Travel Costs.*?(?=\*\*\d)', dotAll: true),
      'transport': RegExp(r'Transportation Options.*?(?=\*\*\d)', dotAll: true),
      'accommodation': RegExp(r'Available Hotels.*?(?=\*\*\d)', dotAll: true),
      'attractions': RegExp(r'Local Attractions.*?(?=\*\*\d|\Z)', dotAll: true),
    };

    for (var key in sections.keys) {
      final match = sections[key]!.firstMatch(data);
      if (match != null) {
        result[key] = match.group(0)!.replaceAll('**', '').trim();
      }
    }
    return result;
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Widget _buildDrawer() {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Menu",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    _controller.toggleDrawer();
                  },
                  icon: const Icon(Icons.close, color: Colors.black54),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.blue),
            title: const Text("Go to Home"),
            onTap: () {
              _controller.toggleDrawer();
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border, color: Colors.red),
            title: const Text("Add to Wishlist"),
            onTap: () {
              final item = WishListModel(
                userId: getCurrentUserId(
                  context,
                ), // Replace with actual user ID
                places: destination,
              );
              addWishlistItem(item);
              _controller.toggleDrawer();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Added to Wishlist"),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.save, color: Colors.green),
            title: const Text("Save for Now"),
            onTap: () {
              final item = SavedModels(
                userId: getCurrentUserId(
                  context,
                ), // Replace with actual user ID
                places: destination,
              );
              addSavedItem(item);
              _controller.toggleDrawer();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Added to Saved Places"),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRichText(String content) {
    final RegExp linkRegExp = RegExp(r'(https?://[^\s]+)');
    final RegExp boldRegExp = RegExp(r'\*(.*?)\:(.*?)(?=\s|$)');

    List<TextSpan> spans = [];
    int lastIndex = 0;

    for (var match in boldRegExp.allMatches(content)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: content.substring(lastIndex, match.start)));
      }

      String boldText = match.group(1)!;
      String remainingText = match.group(2)!;

      spans.add(
        TextSpan(
          text: "$boldText:",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
      spans.add(TextSpan(text: remainingText));

      lastIndex = match.end;
    }

    if (lastIndex < content.length) {
      spans.add(TextSpan(text: content.substring(lastIndex)));
    }

    List<TextSpan> finalSpans = [];
    lastIndex = 0;

    for (var span in spans) {
      String spanText = span.text!;
      for (var match in linkRegExp.allMatches(spanText)) {
        if (match.start > lastIndex) {
          finalSpans.add(
            TextSpan(
              text: spanText.substring(lastIndex, match.start),
              style: span.style,
            ),
          );
        }
        String url = match.group(0)!;
        finalSpans.add(
          TextSpan(
            text: url,
            style: const TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => _launchURL(url),
          ),
        );
        lastIndex = match.end;
      }

      if (lastIndex < spanText.length) {
        finalSpans.add(
          TextSpan(text: spanText.substring(lastIndex), style: span.style),
        );
      }
      lastIndex = 0;
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 16, color: Colors.black),
        children: finalSpans,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LiningDrawer(
      direction: DrawerDirection.fromLeftToRight,
      openDuration: const Duration(milliseconds: 250),
      controller: _controller,
      drawer: _buildDrawer(),
      style: LiningDrawerStyle(middleColor: Color(0xFFD4E2FF)),
      child: Scaffold(
        body:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 200.0,
                      floating: false,
                      pinned: true,
                      leading: IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () {
                          _controller.toggleDrawer();
                        },
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(
                          destination.startsWith('*')
                              ? destination.replaceFirst('*', '')
                              : destination + " Trip Details",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                blurRadius: 10.0,
                                color: Colors.black,
                                offset: Offset(2.0, 2.0),
                              ),
                            ],
                          ),
                        ),
                        background: Image.asset(
                          'lib/assets/5574f0f6-dfd8-4c8b-bf7d-8147d238b723.jpeg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoCard(
                              title: "Current Location",
                              content:
                                  currentPosition != null
                                      ? "Current Location: Lat: ${currentPosition!.latitude}, Long: ${currentPosition!.longitude}"
                                      : "Fetching current location...",
                              icon: Icons.location_on,
                              iconColor: Colors.red,
                            ),
                            const SizedBox(height: 16),
                            ...parsedData.entries.map((entry) {
                              IconData icon;
                              Color iconColor;

                              switch (entry.key) {
                                case 'weather':
                                  icon = Icons.cloud;
                                  iconColor = Colors.lightBlue;
                                  break;
                                case 'costs':
                                  icon = Icons.attach_money;
                                  iconColor = Colors.green;
                                  break;
                                case 'transport':
                                  icon = Icons.directions_transit;
                                  iconColor = Colors.orange;
                                  break;
                                case 'accommodation':
                                  icon = Icons.hotel;
                                  iconColor = Colors.purple;
                                  break;
                                case 'attractions':
                                  icon = Icons.restaurant;
                                  iconColor = Colors.deepOrange;
                                  break;
                                default:
                                  icon = Icons.info;
                                  iconColor = Colors.grey;
                              }

                              return Column(
                                children: [
                                  _buildInfoCard(
                                    title: entry.key,
                                    content: entry.value,
                                    icon: icon,
                                    iconColor: iconColor,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        floatingActionButton: FloatingActionButton(
          onPressed: _fetchTravelDetails,
          tooltip: 'Refresh data',
          child: const Icon(Icons.refresh),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String content,
    IconData icon = Icons.info,
    Color iconColor = Colors.blue,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  title.substring(0, 1).toUpperCase() + title.substring(1),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildRichText(content),
          ],
        ),
      ),
    );
  }
}
