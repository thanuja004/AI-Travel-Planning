import 'package:supabase_flutter/supabase_flutter.dart';

class SignInController{

  Future<String> signIn(String email,String password) async{

    try{
      await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      return "Logged in $email";
    }on AuthException{
      return "Failed to login";
    }catch(e){
      return "Failed to login : $e";
    }
  }

}