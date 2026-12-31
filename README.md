# Spotify Widget Companion

iOS app + WidgetKit widget that displays the currently playing track from the Spotify account connected by the user.

## Important limitation
iOS does not expose a public API for a third-party app to inspect the global Now Playing session of every other app. This project uses Spotify's Web API endpoint for currently playing and therefore shows playback associated with the Spotify account authorized in the companion app. It is not a universal audio detector and does not inject a widget into a modified Spotify IPA.

The companion refreshes the track when opened or when the user taps **Actualizar canción**. WidgetKit controls background refresh timing, so updates are not guaranteed to be instantaneous while the companion is closed.

## Spotify setup
1. Create an app in the Spotify Developer Dashboard.
2. Add this exact Redirect URI: `spotifywidgetcompanion://callback`.
3. Copy the app's Client ID into the companion app.
4. Sign in and authorize the requested playback-read scopes.
5. Add **Spotify Now Playing** to the iPhone Home Screen.

The App Group entitlement is `group.com.companion.spotifywidgets`. The app and widget extension must be signed with profiles that enable this same App Group for both bundle identifiers. Change identifiers and App Group if required by your signing provider.

## Build an unsigned IPA
Every push to `main` or manual workflow run builds an unsigned IPA using GitHub Actions. Download it from the workflow run's **Artifacts** section and sign it with KSign or another compatible signer before installing it.

Minimum deployment target: iOS 16.1.
