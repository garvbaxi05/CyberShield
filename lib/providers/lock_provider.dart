import 'package:flutter/material.dart';

class LockProvider extends ChangeNotifier {
  bool locked = true;
  bool isAuthenticating = false;

  void unlock() {
    locked = false;
    notifyListeners();
  }

  void lock() {
    if (isAuthenticating) return;
    locked = true;
    notifyListeners();
  }

  void startAuth() {
    isAuthenticating = true;
  }

  void endAuth() {
    isAuthenticating = false;
  }
}
