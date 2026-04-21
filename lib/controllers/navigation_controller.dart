import 'package:flutter/material.dart';

class NavigationController extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void goToTab(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  // Convenience constants
  static const int homeTab = 0;
  static const int exploreTab = 1;
  static const int flashcardsTab = 2;
  static const int profileTab = 3;
}
