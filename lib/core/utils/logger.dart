class Logger {
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';
  static const String _cyan = '\x1B[36m';

  static void info(String message, [String? tag]) {
    _log('$_blue[INFO] $_reset$message', tag);
  }

  static void success(String message, [String? tag]) {
    _log('$_green[SUCCESS] $_reset$message', tag);
  }

  static void warning(String message, [String? tag]) {
    _log('$_yellow[WARNING] $_reset$message', tag);
  }

  static void error(String message, [String? tag]) {
    _log('$_red[ERROR] $_reset$message', tag);
  }

  static void debug(String message, [String? tag]) {
    _log('$_cyan[DEBUG] $_reset$message', tag);
  }

  static void _log(String message, String? tag) {
    final timestamp = DateTime.now()
        .toIso8601String()
        .split('T')[1]
        .substring(0, 8);
    final tagStr = tag != null ? '$_cyan[$tag]$_reset ' : '';
    // Using print for terminal visibility, developer.log for DevTools
    print('$timestamp $tagStr$message');
  }
}
