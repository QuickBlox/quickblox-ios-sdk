//
//  QuickBloxUIKitStart.swift
//  UIKitSample
//
//  Created by Injoit on 17.11.2026.
//  Copyright © 2026 QuickBlox. All rights reserved.
//

/// Chooses how the sample starts QuickBloxUIKit after login.
///
/// Set `LoginScreen.start` to one of these cases. This is the only place that
/// picks "root view" or "tabs".
///
/// - `rootView` shows `QuickBloxUIKit.Navigation.Coordinator.rootView` and logs
///   out with `onDismiss`. This replaces `QuickBloxUIKit.dialogsView(onExit:)`.
///   The same screen is used on iPhone and iPad. See `CoordinatorRootView`.
/// - `tabs` keeps Dialogs, Settings, and Exit in the sample tab bar.
///   iPhone puts `Coordinator.rootView` in the Dialogs tab
///   (`CoordinatorRootViewPhoneTabs`). iPad does not use `rootView`: it lays
///   the same `Coordinator.router` pieces out itself, with the tab bar in the
///   first column (`CoordinatorRouterPadSplit`).
enum QuickBloxUIKitStart {
    /// `Navigation.Coordinator.rootView` on the whole screen.
    case rootView
    /// Sample tab bar. iPhone embeds `rootView`; iPad uses `Coordinator.router`.
    case tabs

    /// The screen to present for this start choice on the current device.
    func screen(isPhone: Bool) -> QuickBloxUIKitScreen {
        switch self {
        case .rootView:
            return .rootView
        case .tabs:
            if isPhone {
                return .phoneTabs
            }
            return .padSplit
        }
    }
}

/// Screen `LoginScreen` presents for the chosen `QuickBloxUIKitStart`.
enum QuickBloxUIKitScreen {
    /// `QuickBloxUIKit.Navigation.Coordinator.rootView`, logout on dismiss.
    case rootView
    /// `Coordinator.rootView` as the Dialogs tab of a phone `TabView`.
    case phoneTabs
    /// iPad columns built from `Coordinator.router`, with the sample tab bar.
    case padSplit
}
