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
    var inputText: String = "HTTPSについてのレポートを英語で作成"
    
    @ObservationIgnored
    @Shared var isStreaming: Bool
    
    @ObservationIgnored
    @Dependency(ChatSessionKey.self) var chatSession
    
    @ObservationIgnored
    @FetchAll var messages: [Message]
    
    var current: String? = nil

    init(_ chat: Chat) {
        _chat = FetchOne(wrappedValue: chat, Chat.where{ $0.id == chat.id })
        _messages = FetchAll(Message.where{ $0.chatId.eq(chat.id)})
        _isStreaming = Shared(value: false)
    }
    
    func send() {
        guard !inputText.isEmpty else {
            return
        }
        let text = inputText
        inputText = ""
        $isStreaming.withLock{ $0 = true }
        
        Task { [self] in
            do {
                let stream = try await self.chatSession.send(text, in: chat)
                for try await content in stream {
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
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            switch message.role {
                            case .user:
                                UserBubble(viewModel: .init(message))
                                    .id(message.id)
                            case .ai:
                                AIBubble(viewModel: .init(message, isStreaming: viewModel.$isStreaming))
                                    .id(message.id)
                            }
                        }
                        if viewModel.isStreaming, let content = viewModel.current {
                            AIStreamBubble(content: content)
                                .id("streaming")
                            
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.current) { scrollProxy.scrollTo("streaming") }
                .onChange(of: viewModel.messages.last?.content){ scrollProxy.scrollTo(viewModel.messages.last?.id) }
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
                    
                    Button(action: {
                        isInputFocused = false
                        viewModel.send()
                    }) {
                        Image(systemName: "paperplane.fill")
                            .tint(.primary)
                            .padding()
                    }
                    .disabled(viewModel.isStreaming)
                    .glassEffect()
                }
                .padding()
            }
        }
    }
}

// MARK: - Preview
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView(.init(.init(id: UUID(), title: "タイトル", lastUpdated: Date())))
    }
}


