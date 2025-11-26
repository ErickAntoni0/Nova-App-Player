//
//  VideoListView.swift
//  YoutubeAppReplica
//
//  Created by Erick Jair Muciño Antonio on 25/11/25.
//

import SwiftUI

struct VideoListView: View {
    let videos: [Video]

    var body: some View {
        List(videos) { video in
            NavigationLink(destination: VideoDetailView(video: video)) {
                VideoRowView(video: video)
            }
        }
    }
}
