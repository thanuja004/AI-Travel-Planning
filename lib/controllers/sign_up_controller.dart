import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpController {
  Future<String> signUp(
      String username, String email, String password, String confirmPassword) async {

    if (username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      return "Please fill all fields";
    }

    if (password != confirmPassword) {
      return "Passwords do not match";
    }

    if (!RegExp(r"^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email)) {
      return "Invalid email";
    }

    if (password.length < 8) {
      return "Password must be at least 8 characters";
    }
    if (!RegExp(r"[A-Z]").hasMatch(password)) {
      return "Password must contain at least one uppercase letter";
    }
    if (!RegExp(r"[a-z]").hasMatch(password)) {
      return "Password must contain at least one lowercase letter";
    }
    if (!RegExp(r"\d").hasMatch(password)) {
      return "Password must contain at least one digit";
    }
    if (!RegExp(r"[!@#%&*()_+=\-?/<>.,;:\[\]{}|`~]").hasMatch(password)) {
      return "Password must contain at least one special character";
    }

    try {
      // // Check if user already exists
      // final existingUserResponse = await Supabase.instance.client
      //     .from('users') // Make sure this is the correct table storing users
      //     .select()
      //     .eq('email', email);
      //
      // if (existingUserResponse.isNotEmpty) {
      //   return "User already exists";
      // }

      // Sign up user
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          "username": username,
        },
      );

      if (authResponse.user == null) {
        return "An unexpected error occurred, please try again";
      }

      return "OTP sent to ${authResponse.user!.email}";
    } catch (error) {
      debugPrint("Error during sign up: $error");
      return "An error occurred. Please try again later.";
    }
  }
}
