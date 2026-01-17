import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/session_model.dart';
import '../../core/utils/haptics_service.dart';

/// Simple RSVP player provider - streams words one at a time
class PlayerProvider extends ChangeNotifier {
  SessionModel? _currentSession;
  List<String> _words = [];
  int _currentIndex = 0;
  int _wpm = 280;
  bool _isPlaying = false;
  Timer? _timer;
  HapticsStrength _readerHapticsStrength = HapticsStrength.subtle;

  // Getters
  SessionModel? get currentSession => _currentSession;
  int get currentIndex => _currentIndex;
  int get totalWords => _words.length;
  int get wpm => _wpm;
  bool get isPlaying => _isPlaying;
  double get progress => _words.isEmpty ? 0 : _currentIndex / _words.length;
  HapticsStrength get readerHapticsStrength => _readerHapticsStrength;

  String get currentWord => _words.isNotEmpty && _currentIndex < _words.length
      ? _words[_currentIndex]
      : '';

  String? get previousWord =>
      _currentIndex > 0 ? _words[_currentIndex - 1] : null;

  String? get nextWord =>
      _currentIndex < _words.length - 1 ? _words[_currentIndex + 1] : null;

  void loadSession(SessionModel session, {int startingWpm = 280}) {
    _currentSession = session;
    _words = session.originalText
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    _currentIndex = 0;
    _wpm = startingWpm;
    try {
      _readerHapticsStrength =
          HapticsStrengthX.fromId(session.hapticsStrength);
    } catch (_) {
      _readerHapticsStrength = HapticsStrength.subtle;
    }
    _isPlaying = false;
    _timer?.cancel();
    notifyListeners();
  }

  void setReaderHapticsStrength(HapticsStrength strength) {
    _readerHapticsStrength = strength;
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        hapticsStrength: strength.id,
      );
    }
    notifyListeners();
  }

  void updateTitle(String newTitle) {
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(title: newTitle);
      notifyListeners();
    }
  }

  void play() {
    if (_words.isEmpty || _currentIndex >= _words.length) return;
    _isPlaying = true;
    _scheduleNext();
    notifyListeners();
  }

  void pause({bool notify = true}) {
    _isPlaying = false;
    _timer?.cancel();
    if (notify) notifyListeners();
  }

  void togglePlayPause() {
    if (_isPlaying) {
      pause();
    } else {
      play();
    }
  }

  void restart() {
    _currentIndex = 0;
    _isPlaying = false;
    _timer?.cancel();
    notifyListeners();
  }

  void next() {
    if (_currentIndex < _words.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void previous() {
    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }

  void jumpTo(int index) {
    if (index >= 0 && index < _words.length) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void skipForward(int count) {
    _currentIndex = (_currentIndex + count).clamp(0, _words.length - 1);
    notifyListeners();
  }

  void skipBackward(int count) {
    _currentIndex = (_currentIndex - count).clamp(0, _words.length - 1);
    notifyListeners();
  }

  void setWpm(int newWpm) {
    _wpm = newWpm.clamp(60, 800);
    if (_isPlaying) {
      _timer?.cancel();
      _scheduleNext();
    }
    notifyListeners();
  }

  void _scheduleNext() {
    if (!_isPlaying || _currentIndex >= _words.length) {
      if (_currentIndex >= _words.length) {
        _isPlaying = false;
        notifyListeners();
      }
      return;
    }

    final delay = _calculateDelay(_words[_currentIndex]);
    _timer = Timer(Duration(milliseconds: delay), () {
      if (_currentIndex < _words.length - 1) {
        _currentIndex++;
        HapticsService.wordTick(strength: _readerHapticsStrength);
        notifyListeners();
        _scheduleNext();
      } else {
        _isPlaying = false;
        notifyListeners();
      }
    });
  }

  int _calculateDelay(String word) {
    // Base delay from WPM
    final baseDelay = (60000 / _wpm).round();

    // Add delay for longer words
    if (word.length > 8) {
      return (baseDelay * 1.3).round();
    } else if (word.length > 5) {
      return (baseDelay * 1.1).round();
    }

    // Add delay for punctuation
    if (word.endsWith('.') || word.endsWith('!') || word.endsWith('?')) {
      return (baseDelay * 1.5).round();
    } else if (word.endsWith(',') || word.endsWith(';') || word.endsWith(':')) {
      return (baseDelay * 1.2).round();
    }

    return baseDelay;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
