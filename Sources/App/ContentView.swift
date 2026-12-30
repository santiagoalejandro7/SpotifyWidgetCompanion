import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text("Spotify Widget Companion")
                .font(.title2.bold())
            Text("Este widget es una demostración con datos de ejemplo. No puede leer automáticamente la canción reproducida por otra app.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Abrir Spotify") {
                if let url = URL(string: "spotify:") {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
