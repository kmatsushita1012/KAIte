//
//  SettingsView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import Dependencies

@Observable
final class SettingsViewModel {
    @ObservationIgnored
    var userDefaultClient: UserDefaultClientProtocol
    
    var isSimulator: Binding<Bool> {
        Binding(get: { self.userDefaultClient.isSimulator }, set: { [self] new in userDefaultClient.isSimulator = new })
    }
    
    var nativeLanguage: Binding<String?> {
        Binding(get: { self.userDefaultClient.nativeLanguage }, set: { [self] new in userDefaultClient.nativeLanguage = new })
    }
    
    init(userDefaultClient: UserDefaultClientProtocol = UserDefaultClient()){
        self.userDefaultClient = userDefaultClient
    }
}

struct SettingsView: View {
    
    @Bindable var viewModel: SettingsViewModel
    
    var body: some View {
        Form {
            general
            debugMenu
        }
        .navigationTitle("設定")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    var general: some View {
        Section {
            NavigationLink("よくある質問"){
                QuestionListView()
            }
        }
    }
    
    @ViewBuilder
    var debugMenu: some View {
        #if DEBUG
        Section(header: Text("Debug")) {
            isSimulator
        }
        #endif
    }
    
    @ViewBuilder
    var isSimulator: some View {
        Toggle("シュミレーターモード", isOn: viewModel.isSimulator)
    }
}
