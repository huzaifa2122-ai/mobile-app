import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  static const String _userProfileKey = 'user_profile';

  @override
  Future<UserProfile?> getUserProfile(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_userProfileKey);
    if (profileJson != null) {
      try {
        final profileMap = json.decode(profileJson);
        return UserProfile.fromJson(profileMap);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = json.encode(profile.toJson());
    await prefs.setString(_userProfileKey, profileJson);
  }

  @override
  Future<void> updateUserProfile(UserProfile profile) async {
    await saveUserProfile(profile);
  }

  @override
  Future<void> deleteUserProfile(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userProfileKey);
  }
}
