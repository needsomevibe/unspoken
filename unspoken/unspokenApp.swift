//
//  unspokenApp.swift
//  unspoken
//
//  Created by needsomevibe on 22/12/25.
//

import SwiftUI

@main
struct unspokenApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

private struct RootView: View {
    @AppStorage("settings.theme") private var theme: ThemeOption = .system

    var body: some View {
        HonestPollView()
            .preferredColorScheme(theme.colorScheme)
    }
}

