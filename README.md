# Spotify Widget Companion

Starter Xcode project for an independent iOS app + WidgetKit extension.

## Important compatibility note
This project is a UI/prototype scaffold, not a finished Spotify controller. iOS does not provide a general public API for one third-party app/widget to read another app's now-playing metadata or send arbitrary play/pause/skip commands. The supplied Spotify IPA contains a WidgetKit extension (`com.spotify.client.widgetnowplaying`), but a separate app cannot simply host or execute that extension.

The widget currently displays clearly-labelled sample metadata and opens Spotify using its URL scheme when tapped. Live metadata and transport controls require a supported integration exposed by the modified Spotify app (for example, a documented URL scheme, App Intent, shared App Group contract, or companion API).

## Build
1. Open `SpotifyWidgetCompanion.xcodeproj` in Xcode on a Mac.
2. Select the `SpotifyWidgetCompanion` scheme and your iPhone destination.
3. Set a unique signing team / bundle identifiers if needed.
4. Build and run. The widget extension is embedded in the app.
5. Sign the resulting app with your preferred signing workflow. Keep the app and its embedded widget extension signed with the same compatible team/profile.

Minimum deployment target: iOS 16.1 (matching the widget extension minimum found in the supplied IPA).

## Next reverse-engineering step
Inspect the original Spotify widget extension's `Info.plist`, entitlements, and runtime contract to determine whether it relies on app groups or other private/shared interfaces. Do not assume the separate companion can reuse Spotify's extension bundle identifier or entitlements.

## IPA (GitHub Actions)

Cada push a `main` compila la app con el widget incluido y publica
`SpotifyWidgetCompanion.ipa` (sin firmar) en **Releases**. Fírmalo con tu
herramienta de firma antes de instalarlo en el iPhone.
