//
//  SearchBar.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    var onSearch: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Icono de búsqueda
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            // Campo de texto
            TextField("Buscar", text: $text)
                .focused($isFocused)
                .submitLabel(.search)
                .onSubmit {
                    onSearch()
                }
            
            // Botón de cancelar/limpiar
            if !text.isEmpty {
                Button(action: {
                    text = ""
                    isFocused = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color(.systemGray6))
        )
        .padding(.horizontal)
    }
}
