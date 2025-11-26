//
//  VideoPlayerView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI
import AVKit
import AVFoundation
import WebKit
import Combine

struct VideoPlayerView: View {
    let videoID: String
    var onError: (() -> Void)? = nil
    var onLoad: (() -> Void)? = nil
    
    @StateObject private var viewModel = NativeVideoPlayerViewModel()
    @State private var showPlayer = false
    @State private var isLoading = true
    @State private var useWebViewFallback = false
    
    var body: some View {
        ZStack {
            if useWebViewFallback {
                // Fallback a WKWebView si el stream nativo no funciona
                YouTubeWebView(videoID: videoID, onError: onError, onLoad: onLoad)
            } else if showPlayer, let player = viewModel.player {
                // Reproductor nativo de AVPlayer
                VideoPlayer(player: player)
                    .onAppear {
                        player.play()
                        onLoad?()
                    }
                    .onDisappear {
                        player.pause()
                    }
            } else if isLoading {
                // Indicador de carga
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            } else {
                // Error - activar fallback a WebView
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
                .onAppear {
                    // Intentar con WebView como fallback
                    useWebViewFallback = true
                }
            }
        }
        .background(Color.black)
        .task {
            await loadVideo()
        }
    }
    
    private func loadVideo() async {
        isLoading = true
        
        do {
            // Intentar obtener el stream de video
            if let streamURL = try await YouTubeStreamService.shared.getVideoStreamURL(videoID: videoID) {
                await MainActor.run {
                    viewModel.loadVideo(url: streamURL)
                    showPlayer = true
                    isLoading = false
                }
            } else {
                // Si no se puede obtener el stream, usar WebView como fallback
                await MainActor.run {
                    isLoading = false
                    useWebViewFallback = true
                }
            }
        } catch {
            print("Error cargando video: \(error)")
            await MainActor.run {
                isLoading = false
                useWebViewFallback = true
            }
        }
    }
}

@MainActor
class NativeVideoPlayerViewModel: ObservableObject {
    @Published var player: AVPlayer?
    
    init() {
        // Inicializador vacío
    }
    
    func loadVideo(url: URL) {
        let playerItem = AVPlayerItem(url: url)
        self.player = AVPlayer(playerItem: playerItem)
        
        // Configurar para reproducción automática
        player?.automaticallyWaitsToMinimizeStalling = true
        
        // Observar el estado del player
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { _ in
            // Video terminó, puedes agregar lógica aquí si es necesario
        }
    }
    
    func pause() {
        player?.pause()
    }
    
    func play() {
        player?.play()
    }
}

// WKWebView como fallback para cuando no se puede extraer el stream
struct YouTubeWebView: UIViewRepresentable {
    let videoID: String
    var onError: (() -> Void)? = nil
    var onLoad: (() -> Void)? = nil

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        let preferences = WKWebpagePreferences()
        if #available(iOS 14.0, *) {
            preferences.allowsContentJavaScript = true
            configuration.defaultWebpagePreferences = preferences
        }
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.allowsBackForwardNavigationGestures = false
        
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let embedHTML = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html, body { width: 100%; height: 100%; margin: 0; padding: 0; background-color: #000; overflow: hidden; }
                .video-container { position: relative; width: 100%; height: 100%; background-color: #000; }
                iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: none; background-color: #000; }
            </style>
        </head>
        <body>
            <div class="video-container">
                <iframe
                    src="https://www.youtube-nocookie.com/embed/\(videoID)?playsinline=1&autoplay=1&rel=0&modestbranding=1&controls=1"
                    frameborder="0"
                    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                    allowfullscreen>
                </iframe>
            </div>
        </body>
        </html>
        """
        
        if let baseURL = URL(string: "https://www.youtube-nocookie.com") {
            uiView.loadHTMLString(embedHTML, baseURL: baseURL)
        }
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var onError: (() -> Void)?
        var onLoad: (() -> Void)?
        var hasLoaded = false
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if !hasLoaded {
                hasLoaded = true
                onLoad?()
            }
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            onError?()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        let coordinator = Coordinator()
        coordinator.onError = onError
        coordinator.onLoad = onLoad
        return coordinator
    }
}
