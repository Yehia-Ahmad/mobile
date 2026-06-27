class Environment {
  const Environment._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api/',
    // defaultValue: 'http://167.86.71.200/api/',
  );
}
