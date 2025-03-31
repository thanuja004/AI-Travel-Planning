import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OTPController{
  Future<bool> verifyOTP(String otp, String email) async {
    if (otp.isEmpty) {
      return false;
    }

    try{
      final response = await Supabase.instance.client.auth.verifyOTP(type: OtpType.email,token: otp,email: email.toString() );
      if(response.session != null){
        return true;
      }
    }catch(error){
      debugPrint(error.toString());
      return false;
    }
    return false;
  }

  Future<bool> resendOTP(String email) async {
    try{
      final response = await Supabase.instance.client.auth.resend(type: OtpType.signup, email: email.toString());
      if (response.messageId == null) {
        return false;
      }
      //else show success message
      else {
        return true;
      }
    }catch(error){
      debugPrint(error.toString());
      return false;
    }
  }
}