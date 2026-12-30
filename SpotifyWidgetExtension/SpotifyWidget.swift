import WidgetKit
import SwiftUI

struct TrackEntry: TimelineEntry {
    let date: Date
    let title: String
    let artist: String
}

struct TrackProvider: TimelineProvider {
    func placeholder(in context: Context) -> TrackEntry {
        TrackEntry(date: .now, title: "Nombre de canción", artist: "Artista")
    }

    func getSnapshot(in context: Context, completion: @escaping (TrackEntry) -> Void) {
        completion(TrackEntry(date: .now, title: "Nombre de canción", artist: "Artista"))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TrackEntry>) -> Void) {
        let entry = TrackEntry(date: .now, title: "Nombre de canción", artist: "Artista")
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(60 * 30))))
    }
}

struct SpotifyWidgetView: View {
    var entry: TrackProvider.Entry

    var body: some View {
        ZStack {
            Color.black
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(white: 0.18))
                    .frame(width: 66, height: 66)
                    .overlay {
                        Image(systemName: "music.note")
                            .font(.system(size: 25, weight: .semibold))
                            .foregroundStyle(.green)
                    }

                VStack(alignment: .leading, spacing: 5) {
                    Text(entry.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(entry.artist)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                    Text("VISTA DE PRUEBA")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(.green)
                }
                Spacer(minLength: 0)
                Image(systemName: "play.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
            }
            .padding(14)
        }
        .widgetURL(URL(string: "spotify:"))
    }
}

@main
struct SpotifyWidget: Widget {
    let kind = "SpotifyWidgetCompanion"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TrackProvider()) { entry in
            SpotifyWidgetView(entry: entry)
        }
        .configurationDisplayName("Spotify Companion")
        .description("Widget de prueba. Abre Spotify al tocarlo.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
