import WidgetKit
import SwiftUI

private let appGroup = "group.com.companion.spotifywidgets"
struct SpotifyEntry: TimelineEntry {
    let date: Date
    let title: String
    let artist: String
    let isPlaying: Bool
}
struct SpotifyProvider: TimelineProvider {
    func placeholder(in context: Context) -> SpotifyEntry {
        SpotifyEntry(date: .now, title: "Nombre de canción", artist: "Artista", isPlaying: true)
    }
    func getSnapshot(in context: Context, completion: @escaping (SpotifyEntry) -> Void) {
        completion(readEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SpotifyEntry>) -> Void) {
        completion(Timeline(entries: [readEntry()], policy: .after(.now.addingTimeInterval(300))))
    }
    private func readEntry() -> SpotifyEntry {
        let d = UserDefaults(suiteName: appGroup)
        return SpotifyEntry(date: .now, title: d?.string(forKey: "trackTitle") ?? "Conecta Spotify",
            artist: d?.string(forKey: "trackArtist") ?? "Abre la app para iniciar",
            isPlaying: d?.bool(forKey: "isPlaying") ?? false)
    }
}
struct SpotifyWidgetView: View {
    let entry: SpotifyEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "waveform")
                Text(entry.isPlaying ? "REPRODUCIENDO" : "SPOTIFY").font(.caption2.bold())
                Spacer(minLength: 0)
                Circle().fill(entry.isPlaying ? .green : .secondary).frame(width: 7, height: 7)
            }.foregroundStyle(entry.isPlaying ? .green : .secondary)
            Spacer(minLength: 2)
            Text(entry.title).font(.headline).lineLimit(2)
            Text(entry.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            Spacer(minLength: 0)
            Text("Spotify Companion").font(.caption2).foregroundStyle(.tertiary)
        }.padding().widgetURL(URL(string: "spotify:"))
    }
}
@main struct SpotifyWidget: Widget {
    let kind = "SpotifyWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SpotifyProvider()) { entry in
            if #available(iOS 17.0, *) {
                SpotifyWidgetView(entry: entry).containerBackground(.fill.tertiary, for: .widget)
            } else {
                SpotifyWidgetView(entry: entry).background()
            }
        }
            .configurationDisplayName("Spotify Now Playing")
            .description("Muestra la canción actual de la cuenta Spotify conectada.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
