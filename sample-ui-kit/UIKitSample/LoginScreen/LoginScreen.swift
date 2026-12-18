//
//  LoginScreen.swift
//  UIKitSample
//
//  Created by Injoit on 14.06.2023.
//  Copyright © 2023 QuickBlox. All rights reserved.
//

import SwiftUI
import Quickblox
import QuickBloxUIKit
import QuickBloxLog

struct LoginConstant {
    static let enterToChat = "Login to Chat"
    static let login = "Enter your login and password"
    static let signUp = "Enter your login, display name and password"
    
    static let  authorization = "Authorization Processing..."
    static let authorized = "Authorization Successful!"
    static let unAuthorized = "Authorization Failed"
}

enum Hint: String {
    case login = "Use your email or alphanumeric characters in a range from 3 to 50. First character must be a letter."
    case displayName = "Use alphanumeric characters and spaces in a range from 3 to 20. Cannot contain more than one space in a row."
    case password = "Use alphanumeric characters in a range from 8 to 12. First character must be a letter."
}

public struct TabIndex: Hashable {
    public var title: String
    public var systemIcon: String
    
    public init(title: String, systemIcon: String) {
        self.title = title
        self.systemIcon = systemIcon
    }
}

public extension TabIndex {
    static let dialogs = TabIndex(title: "Dialogs",
                                  systemIcon: "message.fill")
    static let settings = TabIndex(title: "Settings",
                                   systemIcon: "gearshape.fill")
    static let exit = TabIndex(title: "Exit",
                               systemIcon: "figure.walk.departure")
    static let enter = TabIndex(title: "Enter",
                                systemIcon: "figure.walk.arrival")
}

struct LoginScreen: View {
    
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var viewModel: LoginViewModel
    @State public var theme: AppTheme = appThemes[UserDefaults.standard.integer(forKey: "Theme")]
    @State private var loginInfo = LoginConstant.login
    @State private var selectedTabIndex: TabIndex = .dialogs
    
    @State private var tabBarVisibility: Visibility = .visible
    @State private var dialogsPresented: Bool = false
    
    /// How to start QuickBloxUIKit after login. See `QuickBloxUIKitStart`.
    private let start: QuickBloxUIKitStart = .tabs
    
    init(viewModel: LoginViewModel = LoginViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
        viewModel.authState = QBSession.current.currentUser != nil
        ? AuthState.authorized : AuthState.unAuthorized
        if start == .rootView {
            tabBarVisibility = .hidden
        }
        setupFeatures()
    }
    
    var body: some View {
        container()
            .environmentObject(viewModel)
    }
    
    @ViewBuilder
    private func container() -> some View {
        switch viewModel.authState {
        case .unAuthorized, .authorization:
            authView()
        case .authorized:
            switch start.screen(isPhone: QuickBloxUIKit.Navigation.Device.isPhone) {
            case .rootView:
                CoordinatorRootView(
                    theme: $theme,
                    tabBarVisibility: $tabBarVisibility,
                    onLogout: { viewModel.disconnect() },
                    setupSettings: setupSettings
                )
            case .phoneTabs:
                CoordinatorRootViewPhoneTabs(
                    theme: $theme,
                    tabBarVisibility: $tabBarVisibility,
                    selection: $selectedTabIndex,
                    authState: $viewModel.authState,
                    setupSettings: setupSettings,
                    settings: { settingsView() },
                    exit: { disconnectView() }
                )
            case .padSplit:
                CoordinatorRouterPadSplit(
                    theme: $theme,
                    tabBarVisibility: $tabBarVisibility,
                    selection: $selectedTabIndex,
                    authState: $viewModel.authState,
                    setupSettings: setupSettings,
                    settings: { settingsView() },
                    exit: { disconnectView() }
                )
            }
        }
    }
    
    @ViewBuilder
    private func launchView() -> some View {
        ZStack {
            Color("backgroundLaunch").ignoresSafeArea()
            ZStack {
                Image("qb-logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 178, height: 154)
                VStack {
                    Spacer()
                    
                    Text("Powered by QuickBlox")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    @ViewBuilder
    private func disconnectView() -> some View {
        ZStack {
            theme.color.mainBackground.ignoresSafeArea()
            Button("Log out") {
                viewModel.disconnect()
            }
            .padding()
            .background(theme.color.incomingBackground)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .onAppear {
            theme = appThemes[UserDefaults.standard.integer(forKey: "Theme")]
            tabBarVisibility = Visibility.visible
        }
    }
    
    @ViewBuilder
    private func authView() -> some View {
        NavigationStack {
            ZStack {
                theme.color.mainBackground.ignoresSafeArea()
                if viewModel.isSignUped {
                    loginView()
                } else {
                    signUpView()
                }
            }
            .onAppear {
                theme = appThemes[UserDefaults.standard.integer(forKey: "Theme")]
                tabBarVisibility = Visibility.hidden
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarTitle(LoginConstant.enterToChat, displayMode: .inline)
            .navigationBarHidden(true)
        }
    }
    
    @ViewBuilder
    private func signUpView() -> some View {
        VStack(spacing: 18) {
            InfoText(loginInfo: $loginInfo).padding(.top, 44)
            
            LoginTextField(theme: theme,
                           login: $viewModel.login,
                           isValidLogin: $viewModel.isValidLogin)
            
            DisplayNameTextField(theme: theme,
                                 displayName: $viewModel.displayName,
                                 isValidDisplayName: $viewModel.isValidDisplayName)
            
            PasswordTextField(theme: theme,
                              password: $viewModel.password,
                              isValidPassword: $viewModel.isValidPassword)
            
            LoginButton("SignUp",
                        isValidForm: $viewModel.isSignUpValidForm,
                        onTapped: {
                viewModel.signUp(withLogin: viewModel.login,
                                 displayName: viewModel.displayName,
                                 password: viewModel.password)
            }, theme: theme)
            
            .onChange(of: viewModel.authState) { authState in
                switch authState {
                case .authorization: loginInfo = LoginConstant.authorization
                case .authorized: loginInfo = LoginConstant.authorized
                case .unAuthorized: loginInfo = LoginConstant.unAuthorized
                }
            }
            
            Spacer()
            
            Button("Login") {
                viewModel.isSignUped = true
                loginInfo = LoginConstant.login
            }
            .padding()
            .background(theme.color.incomingBackground)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
        }
        .padding()
        .onAppear {
            tabBarVisibility = Visibility.hidden
        }
    }
    
    @ViewBuilder
    private func loginView() -> some View {
        VStack(spacing: 18) {
            InfoText(loginInfo: $loginInfo).padding(.top, 44)
            
            LoginTextField(theme: theme,
                           login: $viewModel.login,
                           isValidLogin: $viewModel.isValidLogin)
            
            PasswordTextField(theme: theme,
                              password: $viewModel.password,
                              isValidPassword: $viewModel.isValidPassword)
            
            LoginButton("Login",
                        isValidForm: $viewModel.isLoginValidForm,
                        onTapped: {
                viewModel.login(withLogin: viewModel.login,
                                password: viewModel.password)
            }, theme: theme)
            
            .onChange(of: viewModel.authState) { authState in
                switch authState {
                case .authorization: loginInfo = LoginConstant.authorization
                case .authorized: loginInfo = LoginConstant.authorized
                case .unAuthorized: loginInfo = LoginConstant.unAuthorized
                }
            }
            
            Spacer()
            
            Button("SignUp") {
                viewModel.isSignUped = false
                loginInfo = LoginConstant.signUp
            }
            .padding()
            .background(theme.color.incomingBackground)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding()
        .onAppear {
            tabBarVisibility = Visibility.hidden
        }
    }
    
    @ViewBuilder
    private func settingsView() -> some View {
        SettingsView(theme: $theme, onThemeChanged: setupSettings)
            .onAppear {
                tabBarVisibility = Visibility.visible
            }
    }
    
    private struct InfoText: View {
        @Binding var loginInfo: String
        var body: some View {
            return Text(loginInfo)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(.primary)
        }
    }
    
    private func setupSettings() {
        // Setup Custom Theme
        QuickBloxUIKit.settings.theme = theme
        
        // Hide backButton for Dialogs Screen
        if tabBarVisibility == .visible {
            QuickBloxUIKit.settings.dialogsScreen.header.leftButton.hidden = true
        }
        
        // Setup Background Image for Dialog Screen
        QuickBloxUIKit.settings.dialogScreen.backgroundImage = Image("dialogBackground")
        QuickBloxUIKit.settings.dialogScreen.backgroundImageColor = theme.color.divider
    }
    
    private func setupFeatures() {
        QBSettings.logLevel = .debug
        QBSettings.enableXMPPLogging()
        QuickBloxLog.LogSettings.type = .details
        
        QuickBloxUIKit.feature.ai.smartChatAssistantId = ""
        QuickBloxUIKit.feature.ai.apiKey = ""
        QuickBloxUIKit.feature.ai.ui = AIUISettings(theme)
    }
}
