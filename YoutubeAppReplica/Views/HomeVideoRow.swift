//
//  HomeVideoRow.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct HomeVideoRow: View {
    let video: Video

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: video.thumbnailUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(16/9, contentMode: .fit)
            } placeholder: {
                Rectangle().foregroundColor(.gray.opacity(0.3))
                    .aspectRatio(16/9, contentMode: .fit)
            }

            Text(video.title)
                .font(.headline)
                .lineLimit(2)

            Text(video.channelTitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 10)
    }
}
