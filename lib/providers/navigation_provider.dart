import 'package:flutter/foundation.dart';

class NavigationProvider extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void goToTab(int index) {
    if (index < 0 || index > 4 || index == _index) return;
    _index = index;
    notifyListeners();
  }
}
