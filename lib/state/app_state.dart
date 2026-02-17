import 'package:flutter/material.dart';

import '../models/formula_transfer_data.dart';
import '../services/formula_storage.dart';

class AppState extends ChangeNotifier {
  FormulaTransferData? _pendingTransfer;
  final FormulaStorage _storage = FormulaStorage();
  List<String> _favoriteIds = [];
  bool _isLoadingFavorites = true;

  AppState() {
    _loadFavorites();
  }

  FormulaTransferData? get pendingTransfer => _pendingTransfer;
  List<String> get favoriteIds => List.unmodifiable(_favoriteIds);
  bool get isLoadingFavorites => _isLoadingFavorites;

  Future<void> _loadFavorites() async {
    _favoriteIds = await _storage.loadFavorites();
    _isLoadingFavorites = false;
    notifyListeners();
  }

  bool isFavorite(String formulaId) {
    return _favoriteIds.contains(formulaId);
  }

  Future<void> toggleFavorite(String formulaId) async {
    if (_favoriteIds.contains(formulaId)) {
      _favoriteIds.remove(formulaId);
    } else {
      _favoriteIds.insert(0, formulaId);
    }
    notifyListeners();
    // Persist to storage
    await _storage.saveFavorites(_favoriteIds);
  }

  void setTransfer(FormulaTransferData data) {
    _pendingTransfer = data;
    notifyListeners();
  }

  FormulaTransferData? consumeTransfer({String? targetFormulaId}) {
    final transfer = _pendingTransfer;
    if (transfer == null) {
      return null;
    }
    if (targetFormulaId != null &&
        transfer.targetFormulaId != targetFormulaId) {
      return null;
    }
    _pendingTransfer = null;
    notifyListeners();
    return transfer;
  }

  void clearTransfer() {
    if (_pendingTransfer == null) {
      return;
    }
    _pendingTransfer = null;
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    if (scope == null || scope.notifier == null) {
      throw FlutterError('AppStateScope not found in widget tree.');
    }
    return scope.notifier!;
  }
}
