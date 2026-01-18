import 'package:flutter/material.dart';
import '../../data/services/local_storage_service.dart';

class FoldersProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  List<String> _folders = [];

  FoldersProvider({required LocalStorageService storage}) : _storage = storage {
    loadFolders();
  }

  List<String> get folders => _folders;

  void loadFolders() {
    _folders = _storage.getFolders();
    notifyListeners();
  }

  Future<void> addFolder(String name) async {
    if (name.trim().isEmpty) return;
    await _storage.addFolder(name.trim());
    loadFolders();
  }

  Future<void> deleteFolder(String name) async {
    await _storage.deleteFolder(name);
    loadFolders();
  }
}
