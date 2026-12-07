<!---
Titulo: Flutter Scope
Nome do repositório: flutter_Scope
Data do upload: 07.12.26
Cor do badge: 004AC6
-->

<h1 align="center" id="top">Flutter Scope</h1>

<p align="center">
  <a href="https://github.com/Anderson-Andre-P/flutter_Scope">
    <img alt="Made by Anderson André" src="https://img.shields.io/badge/-Github-004AC6?style=for-the-badge&logo=Github&logoColor=white&link=https://github.com/Anderson-Andre-P" />
  </a>
  <a href="https://www.linkedin.com/in/anderson-andre-pereira/">
    <img alt="Anderson André" src="https://img.shields.io/badge/-Anderson%20André-004AC6?style=for-the-badge&logo=Linkedin&logoColor=white" />
  </a>
  <img alt="Repository size" src="https://img.shields.io/github/repo-size/Anderson-Andre-P/flutter_Scope?style=for-the-badge&label=Repo%20Size:&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <img alt="Upload date" src="https://img.shields.io/badge/flutter__scope-07.12.26-004AC6?style=for-the-badge&labelColor=004AC6">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/Anderson-Andre-P/flutter_Scope?style=for-the-badge&label=last%20commit:&labelColor=004AC6&color=004AC6">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-004AC6?style=for-the-badge&labelColor=004AC6&color=004AC6">
</p>

<p align="center">
  <a href="#about">About</a> &#xa0; | &#xa0;
  <a href="#technologies">Technologies</a> &#xa0; | &#xa0;
  <a href="#how-to-contribute">How to Contribute</a> &#xa0; | &#xa0;
  <a href="#executing-project">Executing Project</a> &#xa0; | &#xa0;
  <a href="#license">License</a> &#xa0; | &#xa0;
  <a href="https://github.com/Anderson-Andre-P" target="_blank">Author</a>
</p>

<p align="center"><b>English</b> &#xa0; | &#xa0; <a href="README-pt-BR.md">Português (Brasil)</a></p>

## Demo

<p align="center"><img alt="Apps" src="docs/screenshots/apps.png" width="260"></p>

| App details | Evidence |
| --- | --- |
| <img alt="App details" src="docs/screenshots/detail.png" width="220"> | <img alt="Evidence" src="docs/screenshots/evidence.png" width="220"> |

| Packages | Insights |
| --- | --- |
| <img alt="Packages" src="docs/screenshots/packages.png" width="220"> | <img alt="Insights" src="docs/screenshots/insights.png" width="220"> |

| Share | Settings |
| --- | --- |
| <img alt="Share" src="docs/screenshots/share.png" width="220"> | <img alt="Settings" src="docs/screenshots/settings.png" width="220"> |

| Dark: Apps | Dark: Insights | Dark: Settings |
| --- | --- | --- |
| <img alt="Apps, dark" src="docs/screenshots/apps-dark.png" width="170"> | <img alt="Insights, dark" src="docs/screenshots/insights-dark.png" width="170"> | <img alt="Settings, dark" src="docs/screenshots/settings-dark.png" width="170"> |

The screenshots were taken on an Android emulator, with its own apps.

## About

You install dozens of apps and have no idea what they are made with. Flutter
Scope looks inside them and tells you which ones were built with Flutter, with
which Dart and Flutter version, and what is in each one. It also shows how many
of your apps use Flutter, the packages they share and the versions they run.

Everything is read from the APK files on your own phone. The app has no
account and no backend, and nothing is uploaded.

#### How it works

1. **Scan.** The app lists your installed apps and opens each APK to look for the
   marks a framework leaves behind. Nothing is changed in this step.
2. **Detect.** `libflutter.so` and the Flutter assets mean Flutter; the Dart
   version is read from the engine itself. React Native is found by its bundle
   and runtime. Anything else is native.
3. **Explore.** Open an app to see the versions, the packages, and the evidence
   that proves each result, file by file.

| Signal | What it is | Where it comes from |
| --- | --- | --- |
| Engine | `libflutter.so` | The APK |
| Dart snapshot | `libapp.so` (release builds) | The APK |
| Assets | `assets/flutter_assets/` | The APK |
| Dart version | Text inside the engine | `libflutter.so` |
| Flutter version | The stable that ships that Dart | A table in the code |

#### Functionalities Implemented

| Section | What it does |
| --- | --- |
| **Apps** | The installed apps with their icon and framework, a summary, search and the Flutter / All / Other filters. Pull down to scan again |
| **Scanning** | Progress of the scan, with the Flutter apps found so far. It can be stopped |
| **App details** | Overview (versions, target SDK, ABI, where it was installed from), Packages and Evidence, with the confidence of the result |
| **Insights** | How many apps use Flutter, the most used packages and the Flutter versions. It refreshes when you come back to the tab |
| **Share** | The list of Flutter apps as CSV, JSON or text, through the system share sheet. The file has the name, the package name and the Flutter version |
| **Settings** | Include system apps, detect other frameworks and the theme: System, Dark or Light |

#### Limits

Being clear about what it can and cannot tell:

- **Android only.** iOS does not let an app read what else is installed, so on
  iOS (and in the tests) the app scans a pretend device.
- **The Flutter version is a range.** The APK only keeps the Dart version, so
  `3.22.x` is shown, never `3.22.2`. A Dart that is not in the table is shown as
  unknown instead of guessed.
- **Packages are partial.** The `pubspec.lock` is not inside an APK. The app
  lists the packages that bundle assets and the native plugins it finds, without
  versions.
- **`QUERY_ALL_PACKAGES`.** It is how the app sees every installed app. Google
  Play restricts it to apps whose core purpose needs it, so a Play release needs
  that declaration.
- **One other framework.** Only React Native is detected besides Flutter. The
  rest counts as native.
- **Not active yet.** "Scan on launch" and the notification switches are saved
  but do nothing yet.

#### Main Achievements

- [x] Clean Architecture by feature, with the layers checked by scripts
- [x] The detection rules are pure Dart, tested without a device
- [x] The APK reader checked against a real `libflutter.so`
- [x] Light and dark themes; the dark one reaches AA contrast on every checked pair
- [ ] Package versions
- [ ] iOS support
- [ ] First public release

## Technologies

The project was developed using the following technologies and tools:

### Mobile

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [Kotlin](https://kotlinlang.org/)

### Architecture

Feature-first Clean Architecture: the domain is pure Dart, the interface is
Flutter, and Kotlin is used only for what Dart cannot do: listing the installed
apps and reading their APKs.

- [Bloc](https://bloclibrary.dev/)
- [GetIt](https://pub.dev/packages/get_it)
- [go_router](https://pub.dev/packages/go_router)
- [Equatable](https://pub.dev/packages/equatable)

### Platform

- [share_plus](https://pub.dev/packages/share_plus)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

### Test

- [flutter_test](https://docs.flutter.dev/testing)
- [bloc_test](https://pub.dev/packages/bloc_test)
- [mocktail](https://pub.dev/packages/mocktail)

## How to Contribute

If you want to contribute to the project, you can follow these steps:

#### Step 1

Fork this repository and clone it to your local machine using the code below.

```bash
git clone https://github.com/Anderson-Andre-P/flutter_Scope.git
```

#### Step 2

Create a new branch with a descriptive name for your contribution.

```bash
git checkout -b my-feature
```

#### Step 3

Implement your modifications or additions. The rules of the code are in
[CLAUDE.md](CLAUDE.md).

#### Step 4

Perform the necessary tests to ensure that your changes work properly.

```bash
bash scripts/analyze.sh
bash scripts/test.sh
```

#### Step 5

Commit your changes and push them to your repository. Messages are in
Portuguese, in the format `tipo(escopo): mensagem`.

```bash
git config core.hooksPath .githooks
git commit -m "feat(apps): adiciona minha funcionalidade"
```

#### Step 6

Open a pull request against this repository, describing your changes and providing additional information if needed.

After your pull request is merged, you can delete your feature branch.

## Executing Project

### Developing

Before running, you need [Git](https://git-scm.com),
[Flutter](https://flutter.dev/) 3.47 or later and the Android SDK installed,
plus an Android device or emulator. Detection only works on Android.

```bash
# Cloning the repository
$ git clone https://github.com/Anderson-Andre-P/flutter_Scope.git

# Accessing the project directory
$ cd flutter_Scope

# Installing the dependencies
$ flutter pub get

# Running the project
$ bash scripts/run.sh
```

The configuration is optional: copy `.env.example.json` to `.env.json` to set
`API_BASE_URL` or `SENTRY_DSN`. The app does not need either one.

### Generating builds

```bash
$ bash scripts/build.sh apk
$ bash scripts/build.sh appbundle
```

### Launcher icon

The icon was drawn in Figcraft, and its sources are in `assets/icon/`. To
generate the Android and iOS icons again:

```bash
$ dart run flutter_launcher_icons
$ git checkout ios/Runner.xcodeproj/project.pbxproj
```

The second command undoes a change that version 0.14.4 of the generator makes
to the Xcode project by mistake.

## Contact

If you have any questions or suggestions about the project, open an
[issue](https://github.com/Anderson-Andre-P/flutter_Scope/issues) or get in touch. Thank you for your
interest and support for the project!

- [LinkedIn](https://www.linkedin.com/in/anderson-andre-pereira/)

## License

This project is licensed under the MIT License. Be sure to read the
[LICENSE](LICENSE.md) file for more details.

<a href="#top">Back to top</a>
