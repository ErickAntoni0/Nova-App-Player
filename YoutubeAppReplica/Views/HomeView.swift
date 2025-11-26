//
//  HomeView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    @State private var searchQuery = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Barra de búsqueda mejorada
                HStack(spacing: 12) {
                    SearchBar(text: $searchQuery) {
                        Task {
                            await vm.search(query: searchQuery)
                        }
                    }
                }
                .padding(.vertical, 8)
                .background(Color(.systemBackground))
                .onChange(of: searchQuery) { oldValue, newValue in
                    if newValue.isEmpty {
                        vm.clearSearch()
                    }
                }
                
                // Contenido: resultados de búsqueda o secciones
                if vm.isSearching {
                    // Mostrar resultados de búsqueda en grid
                    if vm.isLoading {
                        Spacer()
                        ProgressView("Buscando...")
                        Spacer()
                    } else if !vm.searchResults.isEmpty {
                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 16) {
                                ForEach(vm.searchResults) { video in
                                    NavigationLink(destination: VideoDetailView(video: video)) {
                                        VideoGridCard(video: video)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 8)
                        }
                    } else {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundColor(.secondary)
                            
                            if let error = vm.searchError {
                                Text(error)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            } else {
                                Text("No se encontraron videos")
                                    .foregroundColor(.secondary)
                                Text("Intenta con otra búsqueda")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Button("Limpiar búsqueda") {
                                searchQuery = ""
                                vm.clearSearch()
                            }
                            .buttonStyle(.bordered)
                            .padding(.top, 8)
                        }
                        Spacer()
                    }
                } else {
                    // Mostrar secciones de inicio con grid principal
                    if vm.isLoading && vm.sections.isEmpty {
                        Spacer()
                        ProgressView("Cargando...")
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 24) {
                                // Primera sección (Trending) en grid completo
                                if let trendingSection = vm.sections.first(where: { $0.id == "0" }),
                                   !trendingSection.videos.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text(trendingSection.title)
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .padding(.horizontal)
                                        
                                        LazyVGrid(columns: [
                                            GridItem(.flexible(), spacing: 12),
                                            GridItem(.flexible(), spacing: 12)
                                        ], spacing: 16) {
                                            ForEach(trendingSection.videos.prefix(10)) { video in
                                                NavigationLink(destination: VideoDetailView(video: video)) {
                                                    VideoGridCard(video: video)
                                                }
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                    .padding(.top, 8)
                                }
                                
                                // Otras secciones en scroll horizontal
                                ForEach(vm.sections.filter { $0.id != "0" }) { section in
                                    VideoSectionView(section: section)
                                }
                            }
                            .padding(.vertical)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack {
                        Image(systemName: "play.rectangle.fill")
                            .foregroundColor(.red)
                        Text("NOVA | PLAYER")
                            .fontWeight(.bold)
                    }
                }
            }
        }
        .task {
            await vm.loadHome()
        }
    }
}

// Vista para cada sección horizontal
struct VideoSectionView: View {
    let section: VideoSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Título de la sección
            Text(section.title)
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            // Scroll horizontal de videos
            if section.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .padding()
                    Spacer()
                }
            } else if section.videos.isEmpty {
                HStack {
                    Spacer()
                    Text("No hay videos disponibles")
                        .foregroundColor(.secondary)
                        .padding()
                    Spacer()
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(section.videos) { video in
                            NavigationLink(destination: VideoDetailView(video: video)) {
                                CompactVideoCard(video: video)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

// Tarjeta compacta para scroll horizontal
struct CompactVideoCard: View {
    let video: Video
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: video.thumbnailUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(16/9, contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .foregroundColor(.gray.opacity(0.3))
                    .aspectRatio(16/9, contentMode: .fit)
            }
            .frame(width: 200, height: 112)
            .clipped()
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(2)
                    .foregroundColor(.primary)
                
                Text(video.channelTitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 200, alignment: .leading)
        }
    }
}

// Tarjeta para grid de videos
struct VideoGridCard: View {
    let video: Video
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Thumbnail
            AsyncImage(url: URL(string: video.thumbnailUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(16/9, contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .foregroundColor(.gray.opacity(0.3))
                    .aspectRatio(16/9, contentMode: .fit)
            }
            .frame(maxWidth: .infinity)
            .clipped()
            .cornerRadius(12)
            
            // Información del video
            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(2)
                    .foregroundColor(.primary)
                
                Text(video.channelTitle)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 4)
        }
    }
}

#Preview{
    HomeView()
}
