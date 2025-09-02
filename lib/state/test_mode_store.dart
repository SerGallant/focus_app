import 'package:flutter/foundation.dart';
import '../services/test_mode_service.dart';

class TestModeStore extends ChangeNotifier {
  bool _isLoaded = false;
  bool _isTestMode = true;

  bool get isLoaded => _isLoaded;
  bool get isTestMode => _isTestMode;

  Future<void> load() async {
    _isTestMode = await TestModeService.get();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> set(bool enabled) async {
    await TestModeService.set(enabled);
    _isTestMode = enabled;
    notifyListeners();
  }

  Future<void> toggle() => set(!_isTestMode);
}
