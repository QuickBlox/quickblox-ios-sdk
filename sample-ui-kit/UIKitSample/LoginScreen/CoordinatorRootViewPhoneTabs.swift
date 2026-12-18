//
//  CoordinatorRootViewPhoneTabs.swift
//  UIKitSample
//
//  Created by Injoit on 17.11.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxUIKit
import Quickblox

/// Starts QuickBloxUIKit on iPhone inside the sample tab bar.
///
/// The Dialogs tab is `QuickBloxUIKit.Navigation.Coordinator.rootView`.
/// Settings and Exit are the sample's own tabs, passed in as `settings` and
/// `exit`. This replaces wrapping `QuickBloxUIKit.dialogsView(onModifyContent:)`
/// in a `TabView`.
///
/// The dialogs tab bar is visible while `Coordinator.router.navigation.path`
/// is empty and hides after a push. Settings and Exit keep the tab bar visible.
/// Pushes and sheets stay on `Navigation.Coordinator.router`.
struct CoordinatorRootViewPhoneTabs<SettingsContent: View, ExitContent: View>: View {
    @Binding var theme: AppTheme
    @Binding var tabBarVisibility: Visibility
    @Binding var selection: TabIndex
    @Binding var authState: AuthState
    let setupSettings: () -> Void
    @ViewBuilder let settings: () -> SettingsContent
    @ViewBuilder let exit: () -> ExitContent
    @ObservedObject private var navigation: QuickBloxUIKit.Navigation.Router.NavigationStackHolder

    init(
        theme: Binding<AppTheme>,
        tabBarVisibility: Binding<Visibility>,
        selection: Binding<TabIndex>,
        authState: Binding<AuthState>,
        setupSettings: @escaping () -> Void,
        @ViewBuilder settings: @escaping () -> SettingsContent,
        @ViewBuilder exit: @escaping () -> ExitContent
    ) {
        _theme = theme
        _tabBarVisibility = tabBarVisibility
        _selection = selection
        _authState = authState
        self.setupSettings = setupSettings
        self.settings = settings
        self.exit = exit
        _navigation = ObservedObject(
            wrappedValue: QuickBloxUIKit.Navigation.Coordinator.router.navigation
        )
    }

    var body: some View {
        TabView(selection: $selection) {
            QuickBloxUIKit.Navigation.Coordinator.rootView
                .toolbar(
                    RootViewTabBarVisibility.visibility(path: navigation.path),
                    for: .tabBar
                )
                .toolbarBackground(theme.color.mainBackground, for: .tabBar)
                .tabItem {
                    Label(TabIndex.dialogs.title, systemImage: TabIndex.dialogs.systemIcon)
                }
                .tag(TabIndex.dialogs)

            settings()
                .toolbar(.visible, for: .tabBar)
                .toolbarBackground(theme.color.mainBackground, for: .tabBar)
                .tabItem {
                    Label(TabIndex.settings.title, systemImage: TabIndex.settings.systemIcon)
                }
                .tag(TabIndex.settings)

            exit()
                .toolbar(.visible, for: .tabBar)
                .toolbarBackground(theme.color.mainBackground, for: .tabBar)
                .tabItem {
                    Label(
                        authState == .unAuthorized ? TabIndex.enter.title : TabIndex.exit.title,
                        systemImage: authState == .unAuthorized ? TabIndex.enter.systemIcon : TabIndex.exit.systemIcon
                    )
                }
                .tag(TabIndex.exit)
        }
        .accentColor(theme.color.mainElements)
        .onChange(of: authState) { authState in
            selection = authState == .authorized ? TabIndex.dialogs : TabIndex.exit
        }
        .onAppear {
            selection = QBSession.current.currentUser != nil ? TabIndex.dialogs : TabIndex.exit
            authState = QBSession.current.currentUser != nil
            ? AuthState.authorized : AuthState.unAuthorized
            theme = appThemes[UserDefaults.standard.integer(forKey: "Theme")]
            tabBarVisibility = .visible
            setupSettings()
        }
    }
}

/// Tab bar visibility for the iPhone Dialogs tab that hosts `Coordinator.rootView`.
///
/// Visible on the dialog list (`path` is empty). Hidden when a screen is pushed.
enum RootViewTabBarVisibility {

    /// `.visible` when `path` is empty, otherwise `.hidden`.
    static func visibility(
        path: [QuickBloxUIKit.Navigation.Destination]
    ) -> Visibility {
        if path.isEmpty == false {
            return .hidden
        }
        return .visible
    }
}

#Preview("Phone tabs") {
    CoordinatorRootViewPhoneTabs(
        theme: .constant(appThemes[0]),
        tabBarVisibility: .constant(.visible),
        selection: .constant(.dialogs),
        authState: .constant(.authorized),
        setupSettings: {},
        settings: { EmptyView() },
        exit: { EmptyView() }
    )
}
