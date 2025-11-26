//
//  MainTabView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Inicio", systemImage: "house.fill")
                }
                .tag(0)
            
            ShortsView()
                .tabItem {
                    Label("Shorts", systemImage: "play.rectangle.fill")
                }
                .tag(1)
            
            // Botón de crear (centro)
            CreateView()
                .tabItem {
                    Label("", systemImage: "plus.circle.fill")
                }
                .tag(2)
            
            SubscriptionsView()
                .tabItem {
                    Label("Suscripciones", systemImage: "play.rectangle.on.rectangle.fill")
                }
                .tag(3)
            
            LibraryView()
                .tabItem {
                    Label("Biblioteca", systemImage: "person.fill")
                }
                .tag(4)
        }
        .accentColor(.red) // Color rojo de YouTube
    }
}

// Vistas placeholder para las otras secciones
struct ShortsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                Text("Shorts")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("Próximamente")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Shorts")
        }
    }
}

struct CreateView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                Text("Crear")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("Próximamente")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Crear")
        }
    }
}

struct SubscriptionsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "play.rectangle.on.rectangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                Text("Suscripciones")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("Próximamente")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Suscripciones")
        }
    }
}

struct LibraryView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "person.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                Text("Biblioteca")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("Próximamente")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Biblioteca")
        }
    }
}

