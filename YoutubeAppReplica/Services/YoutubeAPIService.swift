//
//  YoutubeAPIService.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation

final class YouTubeAPIService {

    // 🔎 Búsqueda normal
    func search(query: String) async throws -> [Video] {
        let key = EnvironmentKeys.apiKey

        guard !query.isEmpty else { return [] }
        
        // Codificar correctamente la query para URL
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            print("Error: No se pudo codificar la query: \(query)")
            return []
        }

        // Agregar parámetros adicionales para mejorar búsquedas
        let urlString = "https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&q=\(encodedQuery)&maxResults=20&order=relevance&key=\(key)"

        guard let url = URL(string: urlString) else {
            print("Error: URL inválida: \(urlString)")
            return []
        }
        
        print("🔍 Buscando: \(query)")
        print("📡 URL: \(urlString)")

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            // Verificar respuesta HTTP
            if let httpResponse = response as? HTTPURLResponse {
                print("📊 Status Code: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    if let errorString = String(data: data, encoding: .utf8) {
                        print("❌ Error de API: \(errorString)")
                    }
                }
            }
            
            // Intentar decodificar
            let decoder = JSONDecoder()
            let apiResponse = try decoder.decode(SearchResponse.self, from: data)
            print("Encontrados \(apiResponse.items.count) videos")
            
            // Si no hay resultados, imprimir el JSON para debug
            if apiResponse.items.isEmpty {
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("Respuesta vacía. JSON recibido:")
                    print(jsonString.prefix(1000))
                }
            }
            
            return apiResponse.items
        } catch let decodingError as DecodingError {
            print("Error de decodificación:")
            switch decodingError {
            case .keyNotFound(let key, let context):
                print("  - Clave no encontrada: \(key.stringValue) en \(context.debugDescription)")
            case .typeMismatch(let type, let context):
                print("  - Tipo incorrecto: \(type) en \(context.debugDescription)")
            case .valueNotFound(let type, let context):
                print("  - Valor no encontrado: \(type) en \(context.debugDescription)")
            case .dataCorrupted(let context):
                print("  - Datos corruptos: \(context.debugDescription)")
            @unknown default:
                print("  - Error desconocido: \(decodingError)")
            }
            // Intentar ver el JSON crudo para debug (usar datos de la respuesta si están disponibles)
            do {
                let (debugData, _) = try await URLSession.shared.data(from: url)
                if let jsonString = String(data: debugData, encoding: .utf8) {
                    print("JSON recibido (primeros 500 caracteres):")
                    print(String(jsonString.prefix(500)))
                }
            } catch {
                print("  - No se pudo obtener datos para debug")
            }
            throw decodingError
        } catch {
            print("❌ Error general en búsqueda: \(error.localizedDescription)")
            throw error
        }
    }

    // Videos de inicio (recomendados / populares)
    func fetchHomeVideos() async throws -> [Video] {
        let key = EnvironmentKeys.apiKey

        let urlString =
        "https://www.googleapis.com/youtube/v3/videos?part=snippet&chart=mostPopular&regionCode=MX&maxResults=25&key=\(key)"

        guard let url = URL(string: urlString) else { return [] }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TrendingResponse.self, from: data)
        return response.items
    }
    
    // Videos por categoría (Gaming, Música, etc.)
    func fetchVideosByCategory(categoryId: String, maxResults: Int = 10) async throws -> [Video] {
        let key = EnvironmentKeys.apiKey
        
        // Usar la API de búsqueda con filtro de categoría
        let urlString = "https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&videoCategoryId=\(categoryId)&order=viewCount&maxResults=\(maxResults)&key=\(key)"
        
        guard let url = URL(string: urlString) else { return [] }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(SearchResponse.self, from: data)
        return response.items
    }
    
    // Videos trending por categoría
    func fetchTrendingByCategory(categoryId: String, maxResults: Int = 10) async throws -> [Video] {
        let key = EnvironmentKeys.apiKey
        
        let urlString = "https://www.googleapis.com/youtube/v3/videos?part=snippet&chart=mostPopular&videoCategoryId=\(categoryId)&regionCode=MX&maxResults=\(maxResults)&key=\(key)"
        
        guard let url = URL(string: urlString) else { return [] }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TrendingResponse.self, from: data)
        return response.items
    }
}

