import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/saved_models.dart'; // Ensure this file contains SavedModels class

class SavedPlacesPage extends StatefulWidget {
  const SavedPlacesPage({Key? key}) : super(key: key);

  @override
  _SavedPlacesPageState createState() => _SavedPlacesPageState();
}

class _SavedPlacesPageState extends State<SavedPlacesPage> {
  List<SavedModels> savedPlaces = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSavedPlaces();
  }

  // Function to get the current user ID
  String getCurrentUserId() {
    return Supabase.instance.client.auth.currentUser?.id ?? "";
  }

  // Fetch saved places
  Future<void> _fetchSavedPlaces() async {
    setState(() => isLoading = true);

    savedPlaces = await fetchSavedItems(getCurrentUserId());

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Places', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : savedPlaces.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: _fetchSavedPlaces,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: savedPlaces.length,
          itemBuilder: (context, index) {
            return _buildPlaceCard(savedPlaces[index].places, index);
          },
        ),
      ),
    );
  }

  // Card UI for each place
  Widget _buildPlaceCard(String place, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        leading: CircleAvatar(
          backgroundColor: Colors.orangeAccent,
          child: Icon(Icons.bookmark, color: Colors.white),
        ),
        title: Text(
          place.startsWith('* ') ? place.replaceFirst('* ', '') : place,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: const Text("Saved Destination"),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }

  // Empty State when no places are found
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bookmark_border, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 10),
          const Text("No places found in saved items!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey)),
        ],
      ),
    );
  }
}
