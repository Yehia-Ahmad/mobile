class Environment {
  const Environment._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // defaultValue: 'http://localhost:5000/api/',
    defaultValue: 'https://api.kapomatic.com/api/',
  );

  // Shared secret for the device registration endpoints. Order notifications
  // are disabled when it is not provided.
  static const notificationsApiKey = String.fromEnvironment(
    'NOTIFICATIONS_API_KEY',
  );
}
