import 'package:flutter/material.dart';

class UiStateProvider extends ChangeNotifier {
  bool _showOverlays = true;

  bool get showOverlays => _showOverlays;

  void toggleOverlays() {
    _showOverlays = !_showOverlays;
    notifyListeners();
  }

  void setOverlays(bool show) {
    if (_showOverlays != show) {
      _showOverlays = show;
      notifyListeners();
    }
  }
}
