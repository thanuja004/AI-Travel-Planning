import 'package:supabase_flutter/supabase_flutter.dart';

class SavedModels {
  final String userId;
  final String places;

  SavedModels({required this.userId, required this.places});

  // Convert from Supabase JSON to Dart Object
  factory SavedModels.fromJson(Map<String, dynamic> json) {
    return SavedModels(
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

Future<List<SavedModels>> fetchSavedItems(String userId) async {
  final response = await Supabase.instance.client
      .from('saved')
      .select()
      .eq('user_id', userId);

  return response.map((json) => SavedModels.fromJson(json)).toList();
}

Future<void> addSavedItem(SavedModels item) async {
  await Supabase.instance.client.from('saved').insert(item.toJson());
}
