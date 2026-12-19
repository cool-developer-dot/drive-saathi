enum AppFlavor {
  dev,
  prod;

  /// Developer tools such as the component gallery only exist in dev builds.
  bool get isDev => this == AppFlavor.dev;
}
