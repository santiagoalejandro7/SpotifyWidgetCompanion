import SwiftUI
import WidgetKit
import AuthenticationServices
import CryptoKit
import UIKit

private let appGroup = "group.com.companion.spotifywidgets"
private let redirectURI = "spotifywidgetcompanion://callback"

struct ContentView: View {
    @State private var clientID = UserDefaults(suiteName: appGroup)?.string(forKey: "clientID") ?? ""
    @State private var status = "Conecta tu cuenta de Spotify para mostrar la canción actual."
    @State private var title = UserDefaults(suiteName: appGroup)?.string(forKey: "trackTitle") ?? "Sin reproducción"
    @State private var artist = UserDefaults(suiteName: appGroup)?.string(forKey: "trackArtist") ?? "Abre Spotify y reproduce algo"
    @State private var isLoading = false
    @State private var authSession: ASWebAuthenticationSession?

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "waveform").font(.system(size: 42, weight: .semibold)).foregroundStyle(.green)
            Text("Spotify Widget Companion").font(.title2.bold())
            VStack(alignment: .leading, spacing: 8) {
                Text("Spotify Developer Client ID").font(.headline)
                TextField("Pega tu Client ID", text: $clientID)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().textFieldStyle(.roundedBorder)
                Text("En Spotify Developer Dashboard registra esta Redirect URI exacta: \(redirectURI)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Button(isLoading ? "Conectando…" : "Conectar con Spotify") { connect() }
                .buttonStyle(.borderedProminent).tint(.green)
                .disabled(clientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
            Button("Actualizar canción") { Task { await refreshTrack() } }.buttonStyle(.bordered)
            VStack(spacing: 6) {
                Text(title).font(.headline).multilineTextAlignment(.center)
                Text(artist).font(.subheadline).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity).padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            Text(status).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
            Text("Muestra la reproducción de la cuenta Spotify conectada. iOS no permite detectar universalmente el audio de otras apps.")
                .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.padding().task { await refreshTrack() }
    }

    private func connect() {
        let id = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { return }
        UserDefaults(suiteName: appGroup)?.set(id, forKey: "clientID")
        isLoading = true
        let verifier = randomString(length: 64)
        let challenge = Data(SHA256.hash(data: Data(verifier.utf8))).base64URLEncodedString()
        var c = URLComponents(string: "https://accounts.spotify.com/authorize")!
        c.queryItems = [
            URLQueryItem(name: "client_id", value: id),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "scope", value: "user-read-currently-playing user-read-playback-state"),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: challenge)
        ]
        let session = ASWebAuthenticationSession(url: c.url!, callbackURLScheme: "spotifywidgetcompanion") { callback, error in
            Task { @MainActor in
                defer { isLoading = false }
                guard let callback,
                      let code = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value else {
                    status = error?.localizedDescription ?? "No se completó la autorización."
                    return
                }
                do {
                    try await exchangeCode(code, verifier: verifier, clientID: id)
                    status = "Spotify conectado."
                    await refreshTrack()
                } catch { status = "Error al conectar: \(error.localizedDescription)" }
            }
        }
        session.presentationContextProvider = AuthPresentationContext.shared
        session.prefersEphemeralWebBrowserSession = false
        authSession = session
        session.start()
    }

    @MainActor private func refreshTrack() async {
        guard let d = UserDefaults(suiteName: appGroup),
              d.string(forKey: "refreshToken") != nil || d.string(forKey: "accessToken") != nil else {
            status = "Conecta Spotify primero."
            return
        }
        do {
            let token = try await validAccessToken()
            var request = URLRequest(url: URL(string: "https://api.spotify.com/v1/me/player/currently-playing")!)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw SpotifyError.badResponse }
            if http.statusCode == 204 {
                title = "Nada reproduciéndose"; artist = "Reproduce música en Spotify"
                saveTrack(title: title, artist: artist, playing: false)
                status = "No hay reproducción activa."; return
            }
            guard http.statusCode == 200 else { throw SpotifyError.http(http.statusCode) }
            let payload = try JSONDecoder().decode(CurrentlyPlaying.self, from: data)
            title = payload.item?.name ?? "Sin título"
            artist = payload.item?.artists.map(\.name).joined(separator: ", ") ?? "Artista desconocido"
            saveTrack(title: title, artist: artist, playing: payload.is_playing)
            status = payload.is_playing ? "Reproduciendo ahora · Widget actualizado" : "Spotify está pausado."
        } catch {
            let nsError = error as NSError
            status = "Error \(nsError.domain) (\(nsError.code)): \(nsError.localizedDescription)"
        }
    }

    @MainActor private func saveTrack(title: String, artist: String, playing: Bool) {
        let d = UserDefaults(suiteName: appGroup)
        d?.set(title, forKey: "trackTitle"); d?.set(artist, forKey: "trackArtist")
        d?.set(playing, forKey: "isPlaying")
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func exchangeCode(_ code: String, verifier: String, clientID: String) async throws {
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        var form = URLComponents()
        form.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "code_verifier", value: verifier)
        ]
        request.httpBody = form.percentEncodedQuery?.data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: request)
        store(try JSONDecoder().decode(TokenResponse.self, from: data))
    }

    @MainActor private func validAccessToken() async throws -> String {
        let d = UserDefaults(suiteName: appGroup)!
        if let access = d.string(forKey: "accessToken"),
           let expiry = d.object(forKey: "tokenExpiry") as? Date,
           expiry > Date().addingTimeInterval(60) { return access }
        guard let refresh = d.string(forKey: "refreshToken"), let id = d.string(forKey: "clientID") else {
            throw SpotifyError.notConnected
        }
        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        var form = URLComponents()
        form.queryItems = [
            URLQueryItem(name: "client_id", value: id),
            URLQueryItem(name: "grant_type", value: "refresh_token"),
            URLQueryItem(name: "refresh_token", value: refresh)
        ]
        request.httpBody = form.percentEncodedQuery?.data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: request)
        let token = try JSONDecoder().decode(TokenResponse.self, from: data)
        store(token)
        return token.access_token
    }

    @MainActor private func store(_ token: TokenResponse) {
        let d = UserDefaults(suiteName: appGroup)
        d?.set(token.access_token, forKey: "accessToken")
        if let refresh = token.refresh_token { d?.set(refresh, forKey: "refreshToken") }
        d?.set(Date().addingTimeInterval(TimeInterval(token.expires_in)), forKey: "tokenExpiry")
    }

    private func randomString(length: Int) -> String {
        let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        return String((0..<length).compactMap { _ in chars.randomElement() })
    }
}

private enum SpotifyError: Error {
    case notConnected, badResponse, http(Int)
}
private struct TokenResponse: Decodable {
    let access_token: String
    let token_type: String
    let expires_in: Int
    let refresh_token: String?
}
private struct CurrentlyPlaying: Decodable { let is_playing: Bool; let item: Track? }
private struct Track: Decodable { let name: String; let artists: [Artist] }
private struct Artist: Decodable { let name: String }

private final class AuthPresentationContext: NSObject, ASWebAuthenticationPresentationContextProviding {
    static let shared = AuthPresentationContext()
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first(where: \.isKeyWindow) ?? ASPresentationAnchor()
    }
}
private extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString().replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    }
}
