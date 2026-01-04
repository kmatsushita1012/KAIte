//
//  ChatView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/03.
//

import SwiftUI
import MarkdownUI
import SQLiteData

// MARK: - ViewModel
@Observable
@MainActor
final class ChatViewModel: Sendable {
    var chat: Chat
    var showAid: Bool = false
    var inputText: String = ""
    
    @ObservationIgnored
    @Dependency(ChatSessionKey.self) var chatSession
    @ObservationIgnored
    @FetchAll
    var messages: [Message]
    @ObservationIgnored
    @FetchAll
    var blocks: [Block]
    
    init(_ chat: Chat) {
        self.chat = chat
        _messages = FetchAll(Message.where{ $0.chatId.eq(chat.id)})
    }
    
    func send() {
        guard !inputText.isEmpty else {
            debugPrintBlocks(blocks)
            return
        }
        let text = inputText   // ← ここが重要
        inputText = ""
        
        Task { [self] in
            do {
                try await self.chatSession.send(text, in: chat)
            } catch {
                print("Failed \(error)")
            }
        }
    }
}

// MARK: - View
struct ChatView: View {
    @Bindable var viewModel: ChatViewModel
    @State var showJapaneseAid: Bool = false
    
    init(_ viewModel: ChatViewModel){
        self.viewModel = viewModel
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // メインチャットペイン
            VStack {
                ScrollViewReader { scrollProxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(viewModel.messages) { message in
                                switch message.role {
                                case .user:
                                    UserBubble(viewModel: .init(message))
                                case .ai:
                                    AIBubble(viewModel: .init(message))
                                }
                            }
                        }
                        .padding()
                    }
                    .onChange(of: (viewModel.messages.count)) {
                        scrollProxy.scrollTo(viewModel.messages.last?.id)
                    }
                }
            }
            .frame(minWidth: 300)
            
            Divider()
            
            // 補助ペイン
            if showJapaneseAid {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(viewModel.messages, id: \.id) { msg in
                            if (msg.role == .ai) {
                                // 英文に連動した翻訳・注釈
//                                ForEach(msg.blocks) { block in
//                                    JapaneseAidBubble(englishText: block.content)
//                                }
                                
                            }
                        }
                    }
                    .padding()
                }
                .frame(minWidth: 250)
            }
        }
        .toolbar {
            ToolbarItem(placement: .title) {
                Text(viewModel.chat.title)
            }
            ToolbarItem(placement: .primaryAction) {
                Button(action: { viewModel.showAid.toggle() }) {
                    Text(viewModel.showAid ? "Hide JP Aid" : "Show JP Aid")
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                TextField("Type a message...", text: $viewModel.inputText)
                    .onKeyPress(keys: [.return]) {_ in
                        viewModel.send()
                        return .handled
                    }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button(action: {
                    viewModel.send()
                }) {
                    Label("Send", systemImage: "paperplane.fill")
                }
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


func debugPrintBlocks(
    _ blocks: [Block],
    label: String = "",
    maxContentLength: Int = 80
) {
    print("────────── \(label) ──────────")
    print("blocks.count =", blocks.count)

    for (index, block) in blocks.enumerated() {
        let contentPreview = block.content
            .replacingOccurrences(of: "\n", with: "\\n")
            .prefix(maxContentLength)

        print("""
        [\(index)]
          id: \(block.id)
          type: \(block.type)
          content: "\(contentPreview)"
        """)
    }
    print("──────────────────────────────\n")
}
