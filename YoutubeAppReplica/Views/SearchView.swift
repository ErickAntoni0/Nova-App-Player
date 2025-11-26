//
//  SearchView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct SearchView: View {
    @StateObject private var vm = SearchViewModel()

    var body: some View {
        NavigationView {
            VStack {
                TextField("Buscar en YouTube", text: $vm.query)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await vm.search() }
                        hideKeyboard()
                    }

                if vm.isLoading {
                    ProgressView("Buscando…")
                } else {
                    VideoListView(videos: vm.results)
                }

                Spacer()
            }
            .navigationTitle("YouTube Replica")
        }
    }
}

// Ocultar teclado
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}
