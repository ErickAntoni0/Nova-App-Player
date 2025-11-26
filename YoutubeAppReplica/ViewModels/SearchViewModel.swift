//
//  SearchViewModel.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [Video] = []
    @Published var isLoading = false

    private let api = YouTubeAPIService()

    func search() async {
        guard !query.isEmpty else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let res = try await api.search(query: query)
            self.results = res
        } catch {
            print("Error:", error)
        }
    }
}
