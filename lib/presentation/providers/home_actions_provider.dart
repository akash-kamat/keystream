import 'package:flutter/material.dart';

class HomeActionsProvider extends ChangeNotifier {
  Future<void> Function()? _openUpload;
  Future<void> Function()? _openUrl;
  VoidCallback? _openNewSession;

  void register({
    Future<void> Function()? openUpload,
    Future<void> Function()? openUrl,
    VoidCallback? openNewSession,
  }) {
    _openUpload = openUpload;
    _openUrl = openUrl;
    _openNewSession = openNewSession;
  }

  void clear() {
    _openUpload = null;
    _openUrl = null;
    _openNewSession = null;
  }

  Future<void> openUpload() async {
    await _openUpload?.call();
  }

  Future<void> openUrl() async {
    await _openUrl?.call();
  }

  void openNewSession() {
    _openNewSession?.call();
  }
}
