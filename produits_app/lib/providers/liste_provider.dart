import 'package:flutter/foundation.dart';

/// Seule la réponse de la dernière lecture peut remplacer la liste visible.
abstract class ListeProvider<T> extends ChangeNotifier {
  List<T> _items = const [];
  List<T> get items => _items;
  bool isLoading = false;
  String? error;
  int _generation = 0;

  Future<void> load(Future<List<T>> Function() fetch) async {
    final generation = ++_generation;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final data = await fetch();
      if (generation == _generation) _items = List.unmodifiable(data);
    } catch (e) {
      if (generation == _generation) error = e.toString();
    } finally {
      if (generation == _generation) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }
}
