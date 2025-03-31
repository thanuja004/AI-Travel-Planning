import 'package:supabase_flutter/supabase_flutter.dart';

class WishListModel {
  final String userId;
  final String places;

  WishListModel({required this.userId, required this.places});

  // Convert from Supabase JSON to Dart Object
  factory WishListModel.fromJson(Map<String, dynamic> json) {
    return WishListModel(
      userId: json['user_id'] as String,
      places: json['place'] as String, // Ensure 'place' matches DB column name
    );
  }

  // Convert Dart Object to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'place': places, // Ensure 'place' matches DB column name
    };
  }
}


Future<List<WishListModel>> fetchWishlist(String userId) async {
  final response = await Supabase.instance.client
      .from('wishlist')
      .select()
      .eq('user_id', userId);

  return response.map((json) => WishListModel.fromJson(json)).toList();
}

Future<void> addWishlistItem(WishListModel item) async {
  await Supabase.instance.client.from('wishlist').insert(item.toJson());
}
