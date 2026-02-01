import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> signInWithEmailPassword(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw 'Login failed';
      }
    } on AuthException catch (e) {
      throw e.message;
    }
  }

  Future<void> signupWithEmailPassword(String email, String password) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw 'Signup failed';
      }
    } on AuthException catch (e) {
      throw e.message;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;
}