sealed class AppFailure {
  const AppFailure(this.message);

  final String message;
}

final class ConfigurationFailure extends AppFailure {
  const ConfigurationFailure(super.message);
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure(super.message);
}
