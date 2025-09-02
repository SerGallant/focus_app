import 'package:flutter/foundation.dart';
import '../services/token_service.dart';

class TokenStore extends ChangeNotifier {
  int _tokens = 0;
  bool _loaded = false;

  int get tokens => _tokens;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    _tokens = await TokenService.getTokens();
    _loaded = true;
    notifyListeners();
  }

  Future<void> award(int amount) async {
    _tokens = await TokenService.addTokens(amount);
    notifyListeners();
  }

  Future<void> reset() async {
    await TokenService.reset();
    _tokens = 0;
    notifyListeners();
  }
}
