//
//  EnviromentKeys.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import Foundation

enum EnvironmentKeys {

    static let youtubeAPIKey = "YOUTUBE_API_KEY"

    /// Si quisieras leerla desde Info.plist, aquí lo harías.
    /// En este proyecto usaremos directamente youtubeAPIKey.
    static var apiKey: String {
        return youtubeAPIKey
    }
}
