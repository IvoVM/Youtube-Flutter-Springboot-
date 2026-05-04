enum AppRoute {
  login('/login'),
  register('/register'),
  home('/home');

  const AppRoute(this.path);

  final String path;

  static AppRoute get entry => AppRoute.login;
}
