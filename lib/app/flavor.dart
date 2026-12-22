enum AppFlavor {
  dev,
  prod;

  /// Developer tools such as the component gallery only exist in dev builds.
  bool get isDev => this == AppFlavor.dev;
}

/// False in the store app. Flutter sets this name from `--flavor`, so it is
/// known while compiling: code behind it is left out of the store app's file,
/// not only hidden. `tool/check_store_build.sh` looks for leftovers.
const includesDevTools = String.fromEnvironment('FLUTTER_APP_FLAVOR') != 'prod';
