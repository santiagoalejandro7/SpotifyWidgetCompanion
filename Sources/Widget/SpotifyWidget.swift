import WidgetKit
import SwiftUI

struct SpotifyEntry: TimelineEntry {
    let date: Date
    let title: String
    let artist: String
}

struct SpotifyProvider: TimelineProvider {
    func placeholder(in context: Context) -> SpotifyEntry {
        SpotifyEntry(date: .now, title: "Nombre de canción", artist: "Artista")
    }

    func getSnapshot(in context: Context, completion: @escaping (SpotifyEntry) -> Void) {
        completion(SpotifyEntry(date: .now, title: "Nombre de canción", artist: "Artista"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SpotifyEntry>) -> Void) {
        let entry = SpotifyEntry(date: .now, title: "Nombre de canción", artist: "Artista")
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(60 * 30))))
    }
}

struct SpotifyWidgetView: View {
    let entry: SpotifyEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Spotify · Demo", systemImage: "music.note")
                .font(.caption)
                .foregroundStyle(.green)
            Text(entry.title).font(.headline).lineLimit(1)
            Text(entry.artist).font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text("Datos de ejemplo").font(.caption2).foregroundStyle(.secondary)
        }
        .padding()
        .widgetURL(URL(string: "spotify:"))
    }
}

@main
struct SpotifyWidget: Widget {
    let kind = "SpotifyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SpotifyProvider()) { entry in
            SpotifyWidgetView(entry: entry)
        }
        .configurationDisplayName("Spotify Companion")
        .description("Widget de demostración con información de ejemplo.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
