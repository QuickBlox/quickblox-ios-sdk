//
//  CoordinatorRootView.swift
//  UIKitSample
//
//  Created by Injoit on 17.11.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxUIKit

/// Starts QuickBloxUIKit with `Navigation.Coordinator.rootView`.
///
/// Use this when the kit fills the screen and the sample does not add a tab bar.
/// Show `QuickBloxUIKit.Navigation.Coordinator.rootView` and log out in
/// `onDismiss`. That pair replaces `QuickBloxUIKit.dialogsView(onExit:)`.
/// The same view is used on iPhone and iPad. Pushes and sheets stay on
/// `Navigation.Coordinator.router`; the sample does not keep its own path.
struct CoordinatorRootView: View {
    @Binding var theme: AppTheme
    @Binding var tabBarVisibility: Visibility
    let onLogout: () -> Void
    let setupSettings: () -> Void

    var body: some View {
        QuickBloxUIKit.Navigation.Coordinator.rootView
            .onDismiss { onLogout() }
            .onAppear {
                tabBarVisibility = .hidden
                theme = appThemes[UserDefaults.standard.integer(forKey: "Theme")]
                setupSettings()
            }
    }
}

#Preview("Coordinator root view") {
    CoordinatorRootView(
        theme: .constant(appThemes[0]),
        tabBarVisibility: .constant(.hidden),
        onLogout: {},
        setupSettings: {}
    )
}
