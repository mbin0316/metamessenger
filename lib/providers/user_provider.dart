import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String? _profileImagePath;

  String? get profileImagePath => _profileImagePath;

  void updateProfileImage(String path) {
    _profileImagePath = path;
    notifyListeners(); // VERY IMPORTANT
  }
}
