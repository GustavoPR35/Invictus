import 'package:flutter/material.dart';

const bool userCompletedOnboardingFlag = false;

class UserViewModel extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _isOnboardingCompleted = userCompletedOnboardingFlag;
  bool get isOnboardingCompleted => _isOnboardingCompleted;

  void setLoggedIn(bool loggedIn) {
    _isLoggedIn = loggedIn;

    if (loggedIn) {
      _isOnboardingCompleted = false;
    }

    notifyListeners();
  }

  void completeOnboarding() {
    _isOnboardingCompleted = true;
    notifyListeners();
  }
}
