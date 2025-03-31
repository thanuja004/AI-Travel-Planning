import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String getCurrentUserName() {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user != null) {
    return user.userMetadata!['username'];
  } else {
    // Handle case where user is not logged in
    return 'No username found';
  }
}

Future<void> signOut() async {
  await Supabase.instance.client.auth.signOut();
}

String getCurrentUserId(BuildContext context) {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;
  if (user != null) {
    return user.id;
  }
    return 'No user found';
}