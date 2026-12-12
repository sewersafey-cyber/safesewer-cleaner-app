/// SafeSewer cleaner app settings.
///
/// apiBaseUrl = null  -> the app uses built-in mock data (no backend needed).
/// When the backend runs, set e.g. 'http://192.168.1.20:8000/api/v1'
/// or pass it at build time:  flutter run --dart-define=API_BASE_URL=http://...
const String? apiBaseUrl = String.fromEnvironment('API_BASE_URL') == ''
    ? null
    : String.fromEnvironment('API_BASE_URL');

/// Demo worker. Later this comes from a login screen.
const String workerId = 'W-001';

/// Data contract v0.2: the app polls every 5 seconds.
const Duration pollEvery = Duration(seconds: 5);

/// The demo backend (Render free tier) sleeps after 15 min idle and
/// takes about 1 minute to wake, so wait up to 60 s per request.
const Duration httpTimeout = Duration(seconds: 60);
