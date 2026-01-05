//
//  RootView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import SQLiteData

@Observable
final class RootViewModel {
    @ObservationIgnored
    @FetchAll var chats: [Chat]
    
    var current: Chat = .init(id: UUID(), title: "", lastUpdated: Date())
    var isSidebarOpen: Bool = false
    
    @ObservationIgnored
    @Dependency(ChatSessionKey.self) var chatSession
    
    func select(_ chat: Chat){
        current = chat
        isSidebarOpen = false
        Task {
            await chatSession.reload()
        }
    }
    
    func add() {
        current = .init(id: UUID(), title: "", lastUpdated: Date())
        isSidebarOpen = false
        Task{
            await chatSession.create()
        }
    }
    
    func sidebarClosed() -> Void {
        isSidebarOpen = false
    }
}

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
        ZStack(alignment: .leading) {
            
            // ① 背景タップ検知レイヤー（枠外）
            Color.black.opacity(0.01)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.sidebarClosed()
                }
            GeometryReader { geometry in
                VStack {
                    HStack(alignment: .top, spacing: 0) { // 左に寄せるためHStackでwrap
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 16) {
                                sidebar
                            }
                            .padding()
                        }
                        .frame(maxHeight: .infinity)
                        Spacer()
                    }
                }
                .frame(width: geometry.size.width * 0.8, alignment: .topLeading)
                .frame(maxHeight: .infinity, alignment: .top) // VStackを縦いっぱいに
                .glassEffect(.regular, in: .rect(cornerRadius: 16.0))
            }
            .padding()
        }
    }
    
    @ViewBuilder
    var sidebar: some View {
        NavigationLink(destination: { SettingsView(viewModel: .init())}) {
            Label("設定", systemImage: "gearshape")
        }
        .tint(.primary)
        Button(action: {viewModel.add()}) {
            Label("追加", systemImage: "plus.circle")
        }
        .buttonStyle(.plain)
        Divider()
        ForEach(viewModel.chats) { chat in
            Button(action: {viewModel.select(chat)}) {
                Label(chat.title, systemImage: "")
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .buttonStyle(.plain)
            Divider()
        }
    }
}


#Preview {
    RootView(viewModel: .init())
}
