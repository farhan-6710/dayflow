/// The shared public demo account, the same one the web sign-in screen shows.
/// It fills the in-memory profile; Settings can change it until the app closes.
abstract final class DemoAccount {
  static const name = 'Demo User';
  static const email = 'dayflow.demo@gmail.com';
  static const password = 'Dayflow@1234';
}
