//
//  RootView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import SQLiteData

@Observable
@MainActor
final class RootViewModel {
    @ObservationIgnored
    @FetchAll var chats: [Chat]
    
    var isSidebarOpen: Bool = false
    
    @ObservationIgnored
    @Dependency(ChatSessionKey.self) var chatSession
    
    var chatViewModel: ChatViewModel
    
    init () {
        chatViewModel = .init(.init(id: UUID(), title: "", lastUpdated: Date(), createdAt: .now))
        self._chats = FetchAll(Chat.order{ $0.lastUpdated.desc() })
    }
    
    func select(_ chat: Chat){
        chatViewModel = .init(chat)
        isSidebarOpen = false
        Task {
            await chatSession.reload()
        }
    }
    
    func add() {
        chatViewModel = .init(.init(id: UUID(), title: "", lastUpdated: Date(), createdAt: .now))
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
            ChatView(viewModel.chatViewModel)
        }
    }
    
    @ViewBuilder
    var phoneView: some View {
        NavigationStack {
            ZStack{
                ChatView(viewModel.chatViewModel)
                if viewModel.isSidebarOpen {
                    sidebarLayer
                }
                
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement: .topBarLeading){
                    Button(action: {
                        withAnimation {
                            viewModel.isSidebarOpen.toggle()
                        }
                    }){
                        Image(systemName: viewModel.isSidebarOpen ? "xmark": "line.3.horizontal")
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    var sidebarLayer: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.01)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        viewModel.sidebarClosed()
                    }
                }
            GeometryReader { geometry in
                VStack {
                    HStack(alignment: .top, spacing: 0) { // 左に寄せるためHStackでwrap
                        ScrollView(.vertical, showsIndicators: false) {
                            sidebar
                        }
                        .frame(maxHeight: .infinity)
                        Spacer()
                    }
                }
                .frame(width: geometry.size.width * 0.8, alignment: .topLeading)
                .frame(maxHeight: .infinity, alignment: .top) // VStackを縦いっぱいに
                .glassEffect(.regular, in: .rect(cornerRadius: 26))
            }
            .padding()
        }
    }
    
    @ViewBuilder
    var sidebar: some View {
        VStack(alignment: .leading, spacing: 32) {
            NavigationLink(destination: { SettingsView(viewModel: .init())}) {
                Label("設定", systemImage: "gearshape")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .tint(.primary)
            Button(action: {
                withAnimation{
                    viewModel.add()
                }
            }) {
                Label("新しいチャット", systemImage: "square.and.pencil")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .buttonStyle(.plain)
            Divider()
            ForEach(viewModel.chats) { chat in
                Button(action: {
                    withAnimation{
                        viewModel.select(chat)
                    }
                }) {
                    Label(chat.title, systemImage: "")
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 32)
        
    }
}


#Preview {
    RootView(viewModel: .init())
}
