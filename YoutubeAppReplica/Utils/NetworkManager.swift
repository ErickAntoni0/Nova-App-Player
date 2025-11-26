//
//  NetworkManager.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation

class NetworkManager {
    static let shared = NetworkManager()

    private init() {}

    func fetch(url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse,
              http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return data
    }
}
