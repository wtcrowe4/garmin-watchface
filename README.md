# Garmin Connect IQ starter

This folder is a minimal watch-face project for the Garmin Monkey C extension.

## Current machine state

- Requires a current Connect IQ SDK installation.
- Requires Java 21.
- Requires a local Garmin developer key.

## Fix the language server

Install Java 21, then fully restart VS Code.

PowerShell:

```powershell
winget install -e --id Microsoft.OpenJDK.21
```

After install, confirm it works:

```powershell
java -version
```

If VS Code still does not detect Java, add this setting with your JDK root folder:

```jsonc
"monkeyC.javaPath": "<path-to-your-jdk-root>"
```

Then run `Monkey C: Verify Installation` from the command palette.

Do not commit your local Java path or developer key path to a public repository. Keep those in local-only settings.

## Build the starter

1. Open this `starter-watchface` folder in VS Code.
2. Run `Monkey C: Verify Installation`.
3. Run `Monkey C: Build Current Project`.
4. Run `Monkey C: Build for Device` and pick your watch.

## Run in the simulator

1. Open this `starter-watchface` folder directly in VS Code.
2. Open Run and Debug.
3. Select `Run Watch Face (fenix7x)`.
4. Press `F5`.

The Monkey C extension will build the project for the simulator, start the Connect IQ simulator if needed, and launch the watch face on the fenix 7X profile.

If you prefer the command palette flow, use `Run and Debug` after creating a Monkey C launch configuration, or run a build first and then start the debugger.

## First edits you will likely make

- Change supported devices in `manifest.xml` to match your watch.
- Adjust colors and layout in `source/StarterWatchFaceView.mc`.
- Replace `resources/images/icon.png` with your own launcher icon.

If you want an app instead of a watch face next, create a second project with application type `app` and a menu-based UI rather than `WatchUi.WatchFace`.