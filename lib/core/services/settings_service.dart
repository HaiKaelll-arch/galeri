import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyPasswordHash = 'recycle_bin_password_hash';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyIsProMember = 'is_pro_member';

  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_keyDarkMode);
    if (isDark != null) {
      themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
    themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
  }

  // ─── Recycle Bin Password Management ────────────────────────────────────
  static String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  static Future<bool> hasRecycleBinPassword() async {
    final prefs = await SharedPreferences.getInstance();
    final hash = prefs.getString(_keyPasswordHash);
    return hash != null && hash.isNotEmpty;
  }

  static Future<void> setRecycleBinPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final hash = _hashPassword(password);
    await prefs.setString(_keyPasswordHash, hash);
  }

  static Future<bool> verifyRecycleBinPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_keyPasswordHash);
    if (storedHash == null) return false;
    return storedHash == _hashPassword(password);
  }

  // ─── User Profile Settings ──────────────────────────────────────────────
  static Future<Map<String, dynamic>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyUserName) ?? 'Alex Rivera',
      'email': prefs.getString(_keyUserEmail) ?? 'alex.rivera@example.com',
      'isPro': prefs.getBool(_keyIsProMember) ?? true,
    };
  }

  static Future<void> updateUserProfile({
    String? name,
    String? email,
    bool? isPro,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) await prefs.setString(_keyUserName, name);
    if (email != null) await prefs.setString(_keyUserEmail, email);
    if (isPro != null) await prefs.setBool(_keyIsProMember, isPro);
  }
}
