//
//  CoordinatorRouterPadSplit.swift
//  UIKitSample
//
//  Created by Injoit on 17.11.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

import SwiftUI
import QuickBloxUIKit
import Quickblox

/// iPad tab bar built from the same router pieces as `Navigation.Root`.
///
/// `Navigation.Root` is a `NavigationSplitView`: the sidebar is
/// `router.sidebar`, the detail is `router.navigation`, and sheets come from
/// `router.sheet`. This screen keeps those three pieces and adds the sample
/// tabs. It does not use `NavigationSplitView`. A link inside a tab of that
/// split, such as Reactions in Settings, is shown in the detail column and
/// stays there. The router still holds the open chat, so tapping the chat
/// again changes nothing.
///
/// - The first column is a `TabView`. Dialogs is `router.sidebar` in its own
///   `NavigationStack`, so the dialog list keeps its bar and search. Settings
///   and Exit are passed in. The tab bar stays in this column.
/// - The second column is the detail from `Navigation.Root`: a `NavigationStack`
///   on `router.navigation.path`, rooted at `navigation.root`. Changing tabs
///   does not replace it.
/// - Sheets come from `router.sheet`.
///
/// Pushes, dialog selection, and sheets stay on `Coordinator.router`. The sample
/// does not keep its own path.
struct CoordinatorRouterPadSplit<SettingsContent: View, ExitContent: View>: View {
    @Binding var theme: AppTheme
    @Binding var tabBarVisibility: Visibility
    @Binding var selection: TabIndex
    @Binding var authState: AuthState
    let setupSettings: () -> Void
    @ViewBuilder let settings: () -> SettingsContent
    @ViewBuilder let exit: () -> ExitContent
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject private var sidebar: QuickBloxUIKit.Navigation.Router.DestinationHolder
    @ObservedObject private var navigation: QuickBloxUIKit.Navigation.Router.NavigationStackHolder
    @ObservedObject private var root: QuickBloxUIKit.Navigation.Router.DestinationHolder
    @ObservedObject private var sheet: QuickBloxUIKit.Navigation.Router.SheetStackHolder

    private let sidebarColumnWidth: CGFloat = 375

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
        let navigation = QuickBloxUIKit.Navigation.Coordinator.router.navigation
        _sidebar = ObservedObject(
            wrappedValue: QuickBloxUIKit.Navigation.Coordinator.router.sidebar
        )
        _navigation = ObservedObject(wrappedValue: navigation)
        _root = ObservedObject(wrappedValue: navigation.root)
        _sheet = ObservedObject(
            wrappedValue: QuickBloxUIKit.Navigation.Coordinator.router.sheet
        )
    }

    var body: some View {
        columns
            .background(theme.color.mainBackground)
            .sheet(item: $sheet.destination) { route in
                NavigationStack(path: $sheet.path) {
                    route.build()
                        .navigationDestination(for: QuickBloxUIKit.Navigation.Destination.self) { route in
                            route.build()
                        }
                }
            }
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

    @ViewBuilder
    private var columns: some View {
        if horizontalSizeClass == .compact {
            if detailIsPlaceholder {
                columnTabs
            } else {
                detailColumn
            }
        } else {
            HStack(spacing: 0) {
                columnTabs
                    .frame(width: sidebarColumnWidth)
                Rectangle()
                    .fill(theme.color.divider)
                    .frame(width: 1)
                detailColumn
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private var columnTabs: some View {
        TabView(selection: $selection) {
            NavigationStack {
                sidebar.destination?.build()
                    .id(sidebar.destination?.id)
            }
            .toolbar(.visible, for: .tabBar)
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
        // On iPad a TabView in a regular size class draws its bar at the top,
        // over the navigation bar of the dialog list. Asking for the compact
        // layout keeps the bar at the bottom of the column, as on iPhone.
        .environment(\.horizontalSizeClass, .compact)
    }

    private var detailColumn: some View {
        NavigationStack(path: $navigation.path) {
            root.destination?.build()
                .id(root.destination?.id)
                .navigationDestination(for: QuickBloxUIKit.Navigation.Destination.self) { route in
                    route.build()
                }
                .toolbar {
                    if horizontalSizeClass == .compact, navigation.path.isEmpty {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button {
                                QuickBloxUIKit.Navigation.selectDetail(.emptyDialog)
                            } label: {
                                Image(systemName: "chevron.backward")
                            }
                            .accessibilityLabel(TabIndex.dialogs.title)
                        }
                    }
                }
        }
    }

    /// `Navigation.Root` shows an empty dialog until a chat is selected.
    private var detailIsPlaceholder: Bool {
        switch root.destination {
        case .none, .emptyDialog:
            return true
        default:
            return false
        }
    }
}

#Preview("Pad split") {
    CoordinatorRouterPadSplit(
        theme: .constant(appThemes[0]),
        tabBarVisibility: .constant(.visible),
        selection: .constant(.dialogs),
        authState: .constant(.authorized),
        setupSettings: {},
        settings: { EmptyView() },
        exit: { EmptyView() }
    )
}
