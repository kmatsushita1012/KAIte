//
//  ChatView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/03.
//

import SwiftUI
import MarkdownUI
import SQLiteData
import Sharing

// MARK: - ViewModel
@Observable
@MainActor
final class ChatViewModel {
    @ObservationIgnored
    @FetchOne var chat: Chat
    var showAid: Bool = false
    var inputText: String = {
        #if DEBUG
        "HTTPSについてのレポートを、本文を英語で作成"
        #else
        ""
        #endif
    }()
    @ObservationIgnored
    @Shared var isStreaming: Bool
    
    @ObservationIgnored
    @Dependency(ChatSessionKey.self) var chatSession
    
    @ObservationIgnored
    @FetchAll var messages: [Message]
    
    var current: [Block]? = nil
    
    var lastUserMessageId: Message.ID? {
        messages.last{ $0.role == .user }?.id
    }
    
    private var task: Task<Void, Error>?

    init(_ chat: Chat) {
        _chat = FetchOne(wrappedValue: chat, Chat.where{ $0.id == chat.id })
        _messages = FetchAll(Message.where{ $0.chatId.eq(chat.id)}.order{ $0.createdAt.asc() })
        _isStreaming = Shared(value: false)
    }
    
    func send() {
        guard !inputText.isEmpty else {
            return
        }
        let text = inputText
        inputText = ""
        $isStreaming.withLock{ $0 = true }
        
        task = Task { [self] in
            do {
                let stream = try await self.chatSession.send(text, in: chat)
                for try await content in stream {
                    try Task.checkCancellation()
                    await MainActor.run {
                        current = content
                    }
                }
            } catch {
                print("Failed \(error)")
            }
            await MainActor.run {
                current = nil
                self.$isStreaming.withLock{ $0 = false }
            }
        }
    }
    
    func stopStreaming() {
        task?.cancel()
        Task { [self] in
            try? await self.chatSession.stop()
        }
        $isStreaming.withLock{
            $0 = false
        }
    }
}

// MARK: - View
struct ChatView: View {
    @Bindable var viewModel: ChatViewModel
    @State var showJapaneseAid: Bool = false
    @FocusState private var isInputFocused: Bool
    
    init(_ viewModel: ChatViewModel){
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack {
            if viewModel.messages.isEmpty {
                placeholder
            } else {
                scrollView
            }
        }
        .toolbar {
            ToolbarItem(placement: .title) {
                Text(viewModel.chat.title)
            }
        }
        .safeAreaInset(edge: .bottom) {
            GlassEffectContainer {
                HStack(alignment: .bottom) {
                    DynamicHeightTextEditor(text: $viewModel.inputText, placeholder: "質問してみましょう", maxHeight: 320)
                        .padding(.horizontal, 8)
                        .focused($isInputFocused)
                        .glassEffect(.regular, in: .rect(cornerRadius: 26))
                    if !viewModel.isStreaming {
                        Button(action: {
                            isInputFocused = false
                            viewModel.send()
                        }) {
                            Image(systemName: "paperplane.fill")
                                .tint(.primary)
                                .padding()
                        }
                        .glassEffect()
                    } else {
                        Button(action: {
                            isInputFocused = false
                            viewModel.stopStreaming()
                        }) {
                            Image(systemName: "pause.fill")
                                .tint(.primary)
                                .padding()
                        }
                        .glassEffect()
                    }
                    
                }
                .padding()
            }
        }
    }
    
    @ViewBuilder
    var placeholder: some View {
        Spacer()
        Text("""
        例:「〇〇についてのレポートを、
         本文を英語で作成してください」
        """)
            .padding()
            .foregroundColor(.secondary)
            .frame(alignment: .center)
        Spacer()
    }
    
    @ViewBuilder
    var scrollView: some View {
        GeometryReader{ proxy in
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            switch message.role {
                            case .user:
                                UserBubble( .init(message))
                                    .id(message.id)
                            case .ai:
                                AIBubble(.init(message, isStreaming: viewModel.$isStreaming))
                                    .id(message.id)
                            }
                        }
                        if viewModel.isStreaming, let current = viewModel.current {
                            AIStreamBubble(current)
                        }
                        if viewModel.isStreaming {
                            Spacer(minLength: proxy.size.height)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.lastUserMessageId) {
                    if let id = viewModel.lastUserMessageId {
                        scrollProxy.scrollTo(id, anchor: .top)
                    }
                }
            }
        }
    }
    
    func scroll(scrollProxy: inout ScrollViewProxy){
        if let id = viewModel.lastUserMessageId {
            scrollProxy.scrollTo(id)
        }
    }
}

// MARK: - Preview
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView(.init(.init(id: UUID(), title: "タイトル", lastUpdated: Date(), createdAt: .now)))
    }
}


