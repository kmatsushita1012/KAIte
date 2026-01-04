//
//  ChatSession.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import Dependencies
import Foundation

enum ChatSessionKey: DependencyKey {
    static let liveValue: ChatSessionProtocol = ChatSession()
}

protocol ChatSessionProtocol: Sendable {
    var isStreaming: Bool { get }
    func send(_ message: String, in chat: Chat) async throws
}

actor ChatSession: ChatSessionProtocol {
    
    @Dependency(MessageRepositoryKey.self) var messageRepository
    @Dependency(BlockRepositoryKey.self) var blockRepository
    @Dependency(AIClientKey.self) var aiClient
    
    private(set) var isStreaming: Bool = false
    
    init() {}
    
    func send(_ message: String, in chat: Chat) async throws {
        guard !message.isEmpty else { return  }
        
        try await saveUserMessage(message, chatId: chat.id)
        let aiMessage = try await createAiMessage(chatId: chat.id)
        
        isStreaming = true
        let stream = await aiClient.genarate(context: message)
        
        var streamingBlocks: [Block] = []
        for try await generatedBlocks in stream {
            let updateCount = min(streamingBlocks.count, generatedBlocks.count)

            for i in 0..<updateCount {
                if let content = generatedBlocks[i].content, streamingBlocks[i].content != content {
                    streamingBlocks[i].content = content
                    try await blockRepository.update(streamingBlocks[i])
                }
            }

            if generatedBlocks.count > streamingBlocks.count {
                for i in streamingBlocks.count..<generatedBlocks.count {
                    guard let block = Block.generated(
                        from: generatedBlocks[i],
                        messageId: aiMessage.id
                    ) else { continue }

                    streamingBlocks.append(block)
                    try await blockRepository.add(streamingBlocks[i])
                }
            }
        }
    }
    
    private func saveUserMessage(_ text: String, chatId: Chat.ID) async throws {
        let messageId = UUID()
        try await messageRepository.add(Message(id: messageId, chatId: chatId, role: .user))
        try await blockRepository.add(.init(id: UUID(), messageId: messageId, type: .plainText, content: text))
    }
    
    private func createAiMessage(chatId: Chat.ID) async throws -> Message {
        let message = Message(id: UUID(), chatId: chatId, role: .ai)
        try await messageRepository.add(message)
        return message
    }
}
