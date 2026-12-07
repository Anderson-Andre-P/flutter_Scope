/// User-facing copy of the apps feature. The copy is English, as in the
/// Flutter Scope design.
abstract final class AppsStrings {
  static const title = 'Apps';
  static const rescan = 'Scan again';
  static const searchHint = 'Search apps';

  static const flutterApps = 'Flutter apps';
  static const topVersion = 'Top version';
  static const reactNative = 'React Native';
  static String ofScanned(int total) => 'of $total scanned';
  static String appCount(int count) => count == 1 ? '1 app' : '$count apps';

  static String filterFlutter(int count) => 'Flutter $count';
  static String filterAll(int count) => 'All $count';
  static String filterOther(int count) => 'Other $count';

  static const badgeNative = 'Native';
  static const badgeReactNative = 'React Native';
  static String badgeFlutter(String? version) =>
      version == null ? 'Flutter' : 'Flutter $version';

  static const emptyTitle = 'No Flutter apps found';
  static String emptyMessage(int total) =>
      'None of the $total apps on this device use Flutter. '
      'Install one and scan again.';
  static const emptySearch = 'No apps match your search';
  static const emptySearchMessage = 'Try another name or package.';
  static const scanAgain = 'Scan again';
  static const showAll = 'Show all apps';

  static const noScanTitle = 'Scan your device';
  static const noScanMessage =
      'Flutter Scope has not looked inside your apps yet. '
      'A scan takes a moment.';
  static const startScan = 'Start scan';

  static const permissionTitle = 'Allow access to the app list';
  static const permissionMessage =
      'Flutter Scope needs to see which apps are installed to look for '
      'Flutter. App files are read on-device and never uploaded.';
  static const allowAccess = 'Allow access';
  static const notNow = 'Not now';
  static const declinedTitle = 'No apps to show';
  static const declinedMessage =
      'Allow access to the app list to find Flutter apps.';

  static const loadFailedTitle = 'Could not load your apps';
  static const loadFailedMessage = 'Something went wrong. Try again.';
  static const retry = 'Try again';
  static const refreshFailed = 'Could not refresh the list. Try again.';

  // Scanning
  static const scanningTitle = 'Scanning';
  static String scanProgress(int scanned, int total) =>
      '$scanned of $total apps';
  static String checking(String package) => 'Checking $package';
  static const foundSoFar = 'Found so far';
  static const stopScan = 'Stop scan';
  static const scanFailed = 'The scan failed. Try again.';

  // Detail
  static const detailTitle = 'App details';
  static const share = 'Share';
  static const tabOverview = 'Overview';
  static const tabPackages = 'Packages';
  static const tabEvidence = 'Evidence';
  static const detectionResult = 'Detection result';
  static const packages = 'Packages';
  static const packagesCaption = 'found in the APK';
  static const plugins = 'Plugins';
  static const pluginsCaption = 'with native code';
  static const noPackages = 'No Flutter packages';
  static const noPackagesMessage = 'Only Flutter apps have packages to list.';
  static const confidenceHigh = 'High confidence';
  static const confidenceMedium = 'Medium confidence';
  static const confidenceLow = 'Low confidence';
  static String signals(int found, int total) =>
      '$found of $total Flutter signals found';
  static const detailFailedTitle = 'Could not load this app';

  // Insights
  static const insightsTitle = 'Insights';
  static const uniquePackages = 'Unique packages';
  static String acrossApps(int count) => 'across ${appCount(count)}';
  static const mostUsedPackages = 'Most used packages';
  static String usedBy(int count) => 'Used by ${appCount(count)}';
  static const flutterVersions = 'Flutter versions';
  static const insightsFailedTitle = 'Could not load insights';

  // Share sheet
  static String shareTitle() => 'Share Flutter apps';
  static String shareMessage(int count) =>
      'Export the list of $count Flutter apps with versions and packages';
  static const formatCsv = 'CSV';
  static const formatCsvHint = 'Spreadsheet';
  static const formatJson = 'JSON';
  static const formatJsonHint = 'For scripts';
  static const formatText = 'Text';
  static const formatTextHint = 'Plain list';
  static const cancel = 'Cancel';
  static const shareFailed = 'Could not open the share sheet. Try again.';

  // Navigation
  static const tabApps = 'Apps';
  static const tabInsights = 'Insights';
  static const tabSettings = 'Settings';
}
