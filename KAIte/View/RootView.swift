//
//  RootView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import SQLiteData

struct RootView: View {
    @Bindable var viewModel: RootViewModel
    
    var body: some View {
        phoneView
    }
    
    @ViewBuilder
    var splitView: some View {
        NavigationSplitView {
            
        } detail: {
            ChatView(.init(viewModel.current))
        }
    }
    
    @ViewBuilder
    var phoneView: some View {
        NavigationStack {
            ZStack{
                ChatView(.init(viewModel.current))
                if viewModel.isSidebarOpen {
                    sidebarLayer
                }
                
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement: .topBarLeading){
                    Button(action: { viewModel.isSidebarOpen.toggle() }){
                        Label("", systemImage: "line.3.horizontal")
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    var sidebarLayer: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 16) {
                sidebar
                Spacer()
            }
            .padding()
            .frame(width: 128)
            .frame(maxHeight: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 16.0))
            .padding(.horizontal)
            Spacer()
        }
    }
    
    @ViewBuilder
    var sidebar: some View {
        ForEach(viewModel.chats) { chat in
            Button(action: {viewModel.select(chat)}) {
                Label(chat.title, systemImage: "")
            }
            .buttonStyle(.plain)
            
        }
    }
}


@Observable
final class RootViewModel {
    @ObservationIgnored
    @FetchAll
    var chats: [Chat]
    var current: Chat = .init(id: UUID(), title: "Hello", lastUpdated: Date())
    var isSidebarOpen: Bool = false
    
    func select(_ chat: Chat){
        current = chat
        isSidebarOpen = false
    }
}

#Preview {
    RootView(viewModel: .init())
}
