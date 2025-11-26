//
//  VideoRowView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct VideoRowView: View {
    let video: Video

    var body: some View {
        HStack {
            AsyncImage(url: URL(string: video.thumbnailUrl)) { img in
                img.resizable()
                    .scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 120, height: 90)
            .clipped()

            VStack(alignment: .leading, spacing: 5) {
                Text(video.title)
                    .font(.headline)
                Text(video.description)
                    .font(.caption)
                    .lineLimit(2)
            }
        }
    }
}

