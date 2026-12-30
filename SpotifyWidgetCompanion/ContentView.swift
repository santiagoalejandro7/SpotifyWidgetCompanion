import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "music.note")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.green)

            Text("Spotify Widget Companion")
                .font(.title2.bold())

            Text("Tu widget está instalado como extensión de esta app. Añádelo desde la galería de widgets de iOS.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Text("Esta versión es una prueba visual. La información de reproducción y los controles reales necesitan una integración compatible con tu Spotify modificado.")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Link(destination: URL(string: "spotify:")!) {
                Label("Abrir Spotify", systemImage: "arrow.up.right.square")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.green, in: Capsule())
                    .foregroundStyle(.black)
            }
        }
        .padding(24)
    }
}
