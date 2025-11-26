//
//  VideoDetailView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct VideoDetailView: View {
    let video: Video
    @State private var showYouTubeFallback = false
    @State private var playerLoaded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Reproductor de video con fallback inteligente
                ZStack {
                    // Intentar cargar el reproductor embebido primero
                    if !showYouTubeFallback {
                        VideoPlayerView(
                            videoID: video.id,
                            onError: {
                                // Si hay error, mostrar fallback inmediatamente
                                showYouTubeFallback = true
                            },
                            onLoad: {
                                playerLoaded = true
                            }
                        )
                        .frame(height: 220)
                        .cornerRadius(12)
                        .opacity(playerLoaded ? 1 : 0)
                    }
                    
                    // Thumbnail del video como fondo
                    AsyncImage(url: URL(string: video.thumbnailUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(16/9, contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.black)
                    }
                    .frame(height: 220)
                    .clipped()
                    .opacity(showYouTubeFallback ? 1 : (playerLoaded ? 0 : 1))
                    
                    // Overlay con botón de reproducción (solo si fallback)
                    if showYouTubeFallback {
                        VStack(spacing: 16) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.white)
                                .shadow(radius: 10)
                            
                            Button(action: {
                                openInYouTube()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "play.rectangle.fill")
                                    Text("Reproducir en YouTube")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.red)
                                .cornerRadius(25)
                                .shadow(radius: 5)
                            }
                            
                            Text("Toca para abrir en YouTube")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(12)
                        .onTapGesture {
                            openInYouTube()
                        }
                    }
                }
                .padding(.horizontal)
                
                // Información del video
                VStack(alignment: .leading, spacing: 12) {
                    Text(video.title)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .padding(.horizontal)
                    
                    HStack {
                        Text(video.channelTitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        
                        // Botón para abrir en YouTube
                        Button(action: {
                            openInYouTube()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.right.square")
                                Text("YouTube")
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                        }
                    }
                    .padding(.horizontal)
                    
                    Divider()
                        .padding(.horizontal)
                    
                    Text("Descripción")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    Text(video.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func openInYouTube() {
        // Intentar abrir en la app de YouTube primero, luego Safari como fallback
        let youtubeAppURL = "youtube://watch?v=\(video.id)"
        let youtubeWebURL = "https://www.youtube.com/watch?v=\(video.id)"
        
        // Intentar abrir en la app de YouTube
        if let appURL = URL(string: youtubeAppURL),
           UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else if let webURL = URL(string: youtubeWebURL) {
            // Fallback a Safari/web
            UIApplication.shared.open(webURL)
        }
    }
}
