//
//  HomeViewModel.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var sections: [VideoSection] = []
    @Published var searchResults: [Video] = []
    @Published var isSearching = false
    @Published var isLoading = false
    @Published var searchError: String?

    private let homeService = YouTubeHomeService()
    private let searchService = YouTubeAPIService()

    func loadHome() async {
        isLoading = true
        defer { isLoading = false }

        // Crear secciones iniciales
        sections = YouTubeCategory.allCases.map { category in
            VideoSection(
                id: category.rawValue,
                title: category.displayName,
                categoryId: category.rawValue,
                videos: [],
                isLoading: false
            )
        }

        // Cargar videos para cada sección en paralelo
        await withTaskGroup(of: (Int, [Video]).self) { group in
            for (index, category) in YouTubeCategory.allCases.enumerated() {
                group.addTask { [weak self] in
                    guard let self = self else { return (index, []) }
                    return await self.loadSection(category: category, index: index)
                }
            }
            
            // Actualizar secciones con los resultados
            for await (index, videos) in group {
                if index < sections.count {
                    // Crear una nueva sección con los videos actualizados
                    var updatedSection = sections[index]
                    updatedSection.videos = videos
                    updatedSection.isLoading = false
                    sections[index] = updatedSection
                }
            }
        }
    }
    
    private func loadSection(category: YouTubeCategory, index: Int) async -> (Int, [Video]) {
        do {
            let videos: [Video]
            
            if category == .trending {
                // Para trending, usar el servicio de home
                videos = try await homeService.fetchHomeVideos()
            } else {
                // Para otras categorías, usar trending por categoría
                videos = try await searchService.fetchTrendingByCategory(
                    categoryId: category.rawValue,
                    maxResults: 10
                )
            }
            
            return (index, videos)
        } catch {
            print("Error cargando sección \(category.displayName):", error)
            return (index, [])
        }
    }
    
    func search(query: String) async {
        guard !query.isEmpty else {
            // Si la búsqueda está vacía, limpiar resultados y mostrar home
            searchResults = []
            isSearching = false
            searchError = nil
            return
        }
        
        isSearching = true
        isLoading = true
        searchError = nil
        defer { 
            isLoading = false
        }

        do {
            let results = try await searchService.search(query: query)
            self.searchResults = results
            if results.isEmpty {
                searchError = "No se encontraron videos para '\(query)'. Intenta con otros términos de búsqueda."
            } else {
                searchError = nil
            }
        } catch {
            print("Error en búsqueda:", error)
            searchResults = []
            searchError = "Error al buscar videos. Verifica tu conexión a internet e intenta nuevamente."
        }
    }
    
    func clearSearch() {
        searchResults = []
        isSearching = false
        searchError = nil
    }
}
