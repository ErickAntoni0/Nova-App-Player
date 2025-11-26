//
//  YoutubeHomeService.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation

final class YouTubeHomeService {

    func fetchHomeVideos() async throws -> [Video] {
        let key = EnvironmentKeys.apiKey

        let urlString =
        "https://www.googleapis.com/youtube/v3/videos?part=snippet,statistics&chart=mostPopular&maxResults=20&regionCode=US&key=\(key)"

        guard let url = URL(string: urlString) else { return [] }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TrendingResponse.self, from: data)
        return response.items
    }
}

