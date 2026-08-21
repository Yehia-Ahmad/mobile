class Environment {
  const Environment._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // defaultValue: 'http://localhost:5000/api/',
    defaultValue: 'https://api.kapomatic.com/api/',
  );
}
