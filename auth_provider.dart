import 'dart:async';
import 'package:flutter/material.dart';
// Firebase imports disabled for compatibility
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  UserProfile? _profile;
  bool _isLoading = false;

  UserProfile? get profile => _profile;
  bool get isLoggedIn => _profile != null;
  bool get isLoading => _isLoading;
  String? get userRole => _profile?.role;
  bool get isBuyer => userRole == 'buyer';
  bool get isSeller => userRole == 'seller';

  AuthProvider() {
    // Mock initial guest user
    _profile = UserProfile(uid: 'guest', email: 'guest@example.com', name: 'Guest', role: 'buyer');
    notifyListeners();
  }

  Future<void> signUp(String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    // Mock delay for realism
    await Future.delayed(const Duration(seconds: 1));

    _profile = UserProfile(
      uid: email.replaceAll(RegExp(r'[@.]'), ''),
      email: email,
      name: email.split('@')[0],
      role: role,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Mock login - assume role based on email (for demo)
    String role = email.contains('seller') ? 'seller' : 'buyer';
    _profile = UserProfile(
      uid: email.replaceAll(RegExp(r'[@.]'), ''),
      email: email,
      name: email.split('@')[0],
      role: role,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    _profile = UserProfile(uid: 'guest', email: 'guest@example.com', name: 'Guest', role: 'buyer');
    notifyListeners();
  }

  Future<void> updateProfile(String name, String? role) async {
    _profile = _profile?.copyWith(
      name: name,
      role: role ?? _profile!.role,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}

