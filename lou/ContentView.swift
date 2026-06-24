//
//  ContentView.swift
//  lou
//
//  Created by Bryan on 6/23/26.
//

import SwiftUI

struct ContentView: View {
    @State private var integrationStore = IntegrationStore()

    var body: some View {
        TabView{
            FeedView()
                .tabItem { Label("Feed", systemImage: "tray.fill") }
            CreateNotifsView()
                .tabItem { Label("Add", systemImage: "plus") }
            BlocksView()
                .tabItem { Label("Blocks", systemImage: "bed.double.fill") }
            BrowseView()
                .tabItem { Label("Browse", systemImage: "network") }
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }
        }
        .environment(integrationStore)
    }
}

#Preview {
    ContentView()
}
