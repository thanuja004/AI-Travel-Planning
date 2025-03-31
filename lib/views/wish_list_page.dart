import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wish_list_model.dart';

class WishListPage extends StatefulWidget {
  const WishListPage({Key? key}) : super(key: key);

  @override
  _WishListPageState createState() => _WishListPageState();
}

class _WishListPageState extends State<WishListPage> {
  List<WishListModel> wishlist = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWishlist();
  }

  // Function to get the current user ID
  String getCurrentUserId() {
    return Supabase.instance.client.auth.currentUser?.id ?? "";
  }

  // Fetch wishlist using provided function
  Future<void> _fetchWishlist() async {
    setState(() => isLoading = true);

    wishlist = await fetchWishlist(getCurrentUserId());

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Wishlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : wishlist.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                onRefresh: _fetchWishlist,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: wishlist.length,
                  itemBuilder: (context, index) {
                    return _buildPlaceCard(wishlist[index].places, index);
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
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 16,
        ),
        leading: CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.location_on, color: Colors.white),
        ),
        title: Text(
          place.startsWith('*') ? place.replaceFirst('*', '') : place,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: const Text("Wishlist Destination"),
      ),
    );
  }

  // Empty State when no places are found
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 10),
          const Text(
            "No places found in your wishlist!",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
