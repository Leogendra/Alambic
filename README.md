# Alambic

<div align="center">
    <img src="assets/branding/icon.svg" alt="Logo" width="100" />
</div>

<div align="center">
    <a href="https://github.com/Leogendra/Alambic/releases/latest">
        <img src="https://img.shields.io/github/v/release/Leogendra/Alambic?label=Download&logo=android" alt="Latest release" />
    </a>
</div>

A notification-first spaced repetition app for Android: distill your knowledge by introducing new cards a few at a time, and review straight from the notification.

Website: [alambic.gatienh.fr](https://alambic.gatienh.fr/)

## Usage

1. In the Groups tab, tap "New", then either pick a ready-to-use group (such as the capitals), or create the group yourself and name it "Capitals".
2. In any view, tap the "+" button and select "Add several cards". You can paste one card per line, with front and back separated by `;`
   ```text
   Capital of Chile;Santiago
   Capital of Kenya;Nairobi
   ```

3. New cards wait in the queue of the group until it distills them: tap "Distill", then each card arrives at the notification time. With the Standard review schedule, it then comes back after 1 day, 2 days, 1 week, 1 month, 3 months and 6 months as long as it is answered correctly.

## Development

### Installation

Requirements: 
- Flutter 3.50
- Android SDK with platform 37

1. Pair & connect device:

   ```bash
   adb pair <ip>:<pairing-port>
   adb connect <ip>:<port>
   ```

2. Build and install:

   ```bash
   flutter build apk --release
   flutter install --release
   ```

The release build is signed with the debug key, so it installs over a debug build and keeps the app's data.

### Hot reload

Start the app once in debug mode on the connected device:

```bash
flutter run
```

Then, while it runs:

- `r`: hot reload, applies code changes in about a second and keeps the current screen and state. VS Code does it on every save.
- `R`: hot restart, restarts the app without rebuilding. Needed for changes to `static final` values, `main()` or app initialization.
- `q`: quit.

After a drift schema change, raise `schemaVersion`, run `dart run build_runner build` then `dart run drift_dev make-migrations`, write the migration step, then hot restart.

## License

Alambic is source available under the [PolyForm Noncommercial License 1.0.0](LICENSE): anyone may use, change and share it for a noncommercial purpose.
