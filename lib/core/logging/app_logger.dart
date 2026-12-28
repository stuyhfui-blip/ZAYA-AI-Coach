import 'dart:developer' as developer;

abstract interface class AppLogger {
  void info(String message);
  void error(String message, [Object? error, StackTrace? stackTrace]);
}

class DeveloperLogger implements AppLogger {
  const DeveloperLogger();

  @override
  void info(String message) => developer.log(message, name: 'zaya');

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      developer.log(message,
          name: 'zaya', level: 1000, error: error, stackTrace: stackTrace);
}
