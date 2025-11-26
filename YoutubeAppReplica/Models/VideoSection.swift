//
//  VideoSection.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation

struct VideoSection: Identifiable {
    let id: String
    let title: String
    let categoryId: String
    var videos: [Video] = []
    var isLoading: Bool = false
}

// Categorías de YouTube
enum YouTubeCategory: String, CaseIterable {
    case trending = "0"
    case gaming = "20"
    case music = "10"
    case sports = "17"
    case news = "25"
    case entertainment = "24"
    case science = "28"
    
    var displayName: String {
        switch self {
        case .trending: return "Trending"
        case .gaming: return "Gaming"
        case .music: return "Música"
        case .sports: return "Deportes"
        case .news: return "Noticias"
        case .entertainment: return "Entretenimiento"
        case .science: return "Ciencia y Tecnología"
        }
    }
}

