//
//  SettingsView.swift
//  UIKitSample
//
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI

struct SettingsView: View {
    @Binding var theme: AppTheme
    var onThemeChanged: () -> Void

    @State private var selectedTheme: ThemeType?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ThemeSelectBar(theme: theme, selectedSegment: $selectedTheme)
                    .padding(.top, 16)
            }
            .background(theme.color.mainBackground.ignoresSafeArea())
            .onChange(of: selectedTheme) { selectedSegment in
                guard let selectedSegment else { return }
                theme = switchTheme(selectedSegment)
                onThemeChanged()
            }
        }
    }

    private func switchTheme(_ themeType: ThemeType) -> AppTheme {
        switch themeType {
        case .CustomTheme:
            UserDefaults.standard.set(1, forKey: "Theme")
            return appThemes[1]
        default:
            UserDefaults.standard.set(0, forKey: "Theme")
            return appThemes[0]
        }
    }
}
