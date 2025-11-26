//
//  YouTubeStreamService.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation
import AVFoundation

/// Servicio para extraer y obtener streams de video de YouTube
@MainActor
class YouTubeStreamService {
    static let shared = YouTubeStreamService()
    
    private init() {}
    
    /// Obtiene la URL del stream de video de YouTube usando múltiples métodos
    /// - Parameter videoID: El ID del video de YouTube
    /// - Returns: URL del stream de video o nil si no se puede obtener
    func getVideoStreamURL(videoID: String) async throws -> URL? {
        // Método 1: Intentar usar youtube-dl-server o API similar
        if let url = try await getStreamFromAPI(videoID: videoID) {
            return url
        }
        
        // Método 2: Intentar extraer usando método alternativo
        if let url = try await extractStreamURL(videoID: videoID) {
            return url
        }
        
        return nil
    }
    
    /// Intenta obtener el stream usando una API de terceros
    private func getStreamFromAPI(videoID: String) async throws -> URL? {
        // Método mejorado: usar la página de embed de YouTube que es más fácil de parsear
        let embedURL = "https://www.youtube.com/embed/\(videoID)"
        
        guard let url = URL(string: embedURL) else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("en-US,en;q=0.5", forHTTPHeaderField: "Accept-Language")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return nil
            }
            
            // Parsear el HTML para encontrar el stream
            if let html = String(data: data, encoding: .utf8) {
                return try parseStreamFromHTML(html: html, videoID: videoID)
            }
        } catch {
            print("Error obteniendo stream desde API: \(error)")
        }
        
        // Intentar método alternativo con la página de watch
        return try await getStreamFromWatchPage(videoID: videoID)
    }
    
    /// Método alternativo usando la página de watch
    private func getStreamFromWatchPage(videoID: String) async throws -> URL? {
        let watchURL = "https://www.youtube.com/watch?v=\(videoID)"
        
        guard let url = URL(string: watchURL) else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            
            if let html = String(data: data, encoding: .utf8) {
                return try parseStreamFromHTML(html: html, videoID: videoID)
            }
        } catch {
            print("Error obteniendo stream desde watch page: \(error)")
        }
        
        return nil
    }
    
    /// Extrae la URL del stream desde el HTML de YouTube
    private func parseStreamFromHTML(html: String, videoID: String) throws -> URL? {
        // Buscar el objeto ytInitialPlayerResponse que contiene la información del stream
        // YouTube puede tener diferentes variaciones del nombre de la variable
        let patterns = [
            #"var ytInitialPlayerResponse\s*=\s*({.+?});"#,
            #"ytInitialPlayerResponse\s*=\s*({.+?});"#,
            #"window\["ytInitialPlayerResponse"\]\s*=\s*({.+?});"#,
            #"ytInitialPlayerResponse\s*=\s*({.+?});\s*var"#
        ]
        
        var jsonString: String?
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]),
               let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
               let jsonRange = Range(match.range(at: 1), in: html) {
                jsonString = String(html[jsonRange])
                break
            }
        }
        
        guard let jsonString = jsonString,
              let jsonData = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            return nil
        }
        
        // Intentar obtener streamingData
        guard let streamingData = json["streamingData"] as? [String: Any] else {
            return nil
        }
        
        // Intentar obtener el formato de mejor calidad disponible
        if let formats = streamingData["formats"] as? [[String: Any]] {
            // Filtrar formatos que tienen URL directa y son de video
            let videoFormats = formats.compactMap { format -> (Int, URL)? in
                guard let mimeType = format["mimeType"] as? String,
                      mimeType.contains("video/mp4") || mimeType.contains("video/webm"),
                      let itag = format["itag"] as? Int,
                      let urlString = format["url"] as? String,
                      let url = URL(string: urlString) else {
                    return nil
                }
                return (itag, url)
            }
            
            // Ordenar por itag (mayor = mejor calidad generalmente)
            let sortedFormats = videoFormats.sorted { $0.0 > $1.0 }
            
            if let bestFormat = sortedFormats.first {
                print("✅ Stream encontrado con itag: \(bestFormat.0)")
                return bestFormat.1
            }
        }
        
        // Si no hay formats, intentar con adaptiveFormats
        if let adaptiveFormats = streamingData["adaptiveFormats"] as? [[String: Any]] {
            // Buscar formato de video (mimeType contiene "video")
            let videoFormats = adaptiveFormats.compactMap { format -> (Int, URL)? in
                guard let mimeType = format["mimeType"] as? String,
                      mimeType.contains("video/mp4") || mimeType.contains("video/webm"),
                      let itag = format["itag"] as? Int,
                      let urlString = format["url"] as? String,
                      let url = URL(string: urlString) else {
                    return nil
                }
                return (itag, url)
            }
            
            let sortedFormats = videoFormats.sorted { $0.0 > $1.0 }
            
            if let bestFormat = sortedFormats.first {
                print("✅ Stream encontrado con itag: \(bestFormat.0)")
                return bestFormat.1
            }
        }
        
        return nil
    }
    
    /// Método alternativo para extraer el stream
    private func extractStreamURL(videoID: String) async throws -> URL? {
        // Este método puede usar una API diferente o técnica alternativa
        // Por ahora, retornamos nil para que se use el fallback
        return nil
    }
    
    /// Obtiene un stream usando un servicio proxy de youtube-dl
    /// Este método usa un servicio público que extrae streams de YouTube
    func getStreamFromProxy(videoID: String) async throws -> URL? {
        // Usar un servicio proxy que ejecuta youtube-dl
        // Ejemplo: https://youtube-dl-server.herokuapp.com/info?url=...
        let proxyURL = "https://www.youtube.com/watch?v=\(videoID)"
        
        // Nota: En producción, deberías usar tu propio servidor proxy
        // o una API confiable que extraiga streams de YouTube
        
        // Por ahora, retornamos nil para usar el método de parsing HTML
        return nil
    }
}

