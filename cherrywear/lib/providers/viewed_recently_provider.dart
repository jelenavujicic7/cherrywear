import 'package:flutter/material.dart';
import 'package:cherrywear/models/viewed_products.dart';
import 'package:uuid/uuid.dart';

import 'account_session.dart';

class ViewedProdProvider with ChangeNotifier {
  ViewedProdProvider(this._session) {
    _session.addListener(clearHistory);
  }

  final AccountSession _session;
  final Map<String, ViewedProdModel> _viewedProdItems = {};

  Map<String, ViewedProdModel> get getViewedProds =>
      Map.unmodifiable(_viewedProdItems);

  void addOrRemoveFromViewedProd({required String productId}) {
    final item = _viewedProdItems.remove(productId);
    _viewedProdItems[productId] =
        item ??
        ViewedProdModel(viewedProdId: const Uuid().v4(), productId: productId);
    notifyListeners();
  }

  void clearHistory() {
    if (_viewedProdItems.isEmpty) return;
    _viewedProdItems.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeListener(clearHistory);
    super.dispose();
  }
}
