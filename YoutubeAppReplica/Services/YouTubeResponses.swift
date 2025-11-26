import Foundation

// Modelo unificado de Video
struct Video: Identifiable, Decodable {
    let id: String
    let title: String
    let description: String
    let thumbnailUrl: String
    let channelTitle: String
    
    // Para búsquedas: el ID viene en "id.videoId"
    // Para trending: el ID viene directamente en "id"
    private enum CodingKeys: String, CodingKey {
        case id
        case snippet
    }
    
    private enum SnippetKeys: String, CodingKey {
        case title
        case description
        case thumbnails
        case channelTitle
    }
    
    private enum ThumbnailKeys: String, CodingKey {
        case medium
        case `default`
    }
    
    struct Thumbnail: Decodable {
        let url: String
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Manejar ID: puede venir como "id" (string en trending) o "id.videoId" (en búsquedas)
        // Primero intentar como objeto (para búsquedas)
        if let idObject = try? container.decode(IdObject.self, forKey: .id),
           let videoId = idObject.videoId {
            // Búsquedas: ID viene en objeto con videoId
            self.id = videoId
        } else if let idString = try? container.decode(String.self, forKey: .id) {
            // Trending videos: ID viene directamente como string
            self.id = idString
        } else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container, debugDescription: "No se pudo decodificar el ID del video")
        }
        
        // Decodificar snippet
        let snippetContainer = try container.nestedContainer(keyedBy: SnippetKeys.self, forKey: .snippet)
        self.title = try snippetContainer.decode(String.self, forKey: .title)
        self.description = try snippetContainer.decode(String.self, forKey: .description)
        self.channelTitle = try snippetContainer.decode(String.self, forKey: .channelTitle)
        
        // Decodificar thumbnail (intentar medium primero, luego default)
        let thumbnailsContainer = try snippetContainer.nestedContainer(keyedBy: ThumbnailKeys.self, forKey: .thumbnails)
        if let medium = try? thumbnailsContainer.decode(Thumbnail.self, forKey: .medium) {
            self.thumbnailUrl = medium.url
        } else if let defaultThumb = try? thumbnailsContainer.decode(Thumbnail.self, forKey: .default) {
            self.thumbnailUrl = defaultThumb.url
        } else {
            // Si no hay medium ni default, lanzar error
            throw DecodingError.dataCorruptedError(forKey: SnippetKeys.thumbnails, in: snippetContainer, debugDescription: "No se pudo decodificar el thumbnail")
        }
    }
    
    // Estructura auxiliar para decodificar ID en búsquedas
    private struct IdObject: Decodable {
        let kind: String?
        let videoId: String?
        
        // La API puede devolver el ID como "videoId" o como parte de un objeto
        enum CodingKeys: String, CodingKey {
            case kind
            case videoId
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            kind = try? container.decode(String.self, forKey: .kind)
            videoId = try? container.decode(String.self, forKey: .videoId)
        }
    }
}

struct SearchResponse: Decodable {
    let items: [Video]
}

struct TrendingResponse: Decodable {
    let items: [Video]
}
