import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // REGISTER
  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString('user_email');

    if (savedEmail != null &&
        savedEmail.toLowerCase() == email.trim().toLowerCase()) {
      return false;
    }

    final passwordHash = sha256.convert(utf8.encode(password)).toString();

    await prefs.setString('user_name', name.trim());
    await prefs.setString('user_email', email.trim().toLowerCase());
    await prefs.setString('user_password_hash', passwordHash);
    await prefs.setBool('user_logged_in', false);

    return true;
  }

  // LOGIN
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString('user_email');
    final savedPasswordHash = prefs.getString('user_password_hash');

    final enteredPasswordHash = sha256
        .convert(utf8.encode(password))
        .toString();

    final success =
        savedEmail == email.trim().toLowerCase() &&
        savedPasswordHash == enteredPasswordHash;

    if (success) {
      await prefs.setBool('user_logged_in', true);
    }

    return success;
  }

  // CHECK LOGIN STATUS
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('user_logged_in') ?? false;
  }

  // GET USER NAME
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  // GET USER EMAIL
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }

  // GET USER PHONE
  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_phone');
  }

  // UPDATE USER NAME
  static Future<void> updateUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name.trim());
  }

  // UPDATE USER EMAIL
  static Future<void> updateUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email.trim().toLowerCase());
  }

  // UPDATE USER PHONE
  static Future<void> updateUserPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', phone.trim());
  }

  // CHANGE PASSWORD
  static Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedHash = prefs.getString('user_password_hash');

    final currentHash = sha256.convert(utf8.encode(currentPassword)).toString();

    if (savedHash == null || savedHash != currentHash) {
      return false;
    }

    final newHash = sha256.convert(utf8.encode(newPassword)).toString();

    await prefs.setString('user_password_hash', newHash);

    return true;
  }

  // GET TRANSACTION PIN
  static Future<String?> getTransactionPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('transaction_pin');
  }

  // UPDATE TRANSACTION PIN
  static Future<bool> updateTransactionPin({
    required String currentPin,
    required String newPin,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedPin = prefs.getString('transaction_pin');

    if (savedPin != null && savedPin != currentPin) {
      return false;
    }

    await prefs.setString('transaction_pin', newPin);
    return true;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_logged_in', false);
  }
}
