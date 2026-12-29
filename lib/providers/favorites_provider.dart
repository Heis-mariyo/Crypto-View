import 'package:material_ui/material_ui.dart';
import '../models/crypto_models.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<CryptoCoin> _favoriteCoins = [];

  List<CryptoCoin> get favoriteCoins => List.unmodifiable(_favoriteCoins);

  String _coinKey(dynamic coin) {
    final parsed = CryptoCoin.fromDynamic(coin);
    return parsed.id.isNotEmpty ? parsed.id : parsed.symbol;
  }

  void toggleFavorite(dynamic coin) {
    final parsed = CryptoCoin.fromDynamic(coin);
    final key = _coinKey(parsed);
    final index = _favoriteCoins.indexWhere((c) => _coinKey(c) == key);

    if (index >= 0) {
      _favoriteCoins.removeAt(index);
    } else {
      _favoriteCoins.add(parsed);
    }

    notifyListeners();
  }

  bool isFavorite(dynamic coin) {
    final key = _coinKey(coin);
    return _favoriteCoins.any((c) => _coinKey(c) == key);
  }

  /// Refreshes stored favorite quotes when fresh market data arrives.
  void syncWithMarkets(List<CryptoCoin> marketCoins) {
    if (_favoriteCoins.isEmpty || marketCoins.isEmpty) return;
    final byKey = {for (final c in marketCoins) _coinKey(c): c};
    var changed = false;
    for (var i = 0; i < _favoriteCoins.length; i++) {
      final updated = byKey[_coinKey(_favoriteCoins[i])];
      if (updated != null && updated.price != _favoriteCoins[i].price) {
        _favoriteCoins[i] = updated;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}
