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
    var isStreaming: Bool { get async }
    func send(_ message: String, in chat: Chat) async throws
}

actor ChatSession: ChatSessionProtocol {
    
    @Dependency(MessageRepositoryKey.self) var messageRepository
    @Dependency(BlockRepositoryKey.self) var blockRepository
    @Dependency(FoundationModelClientKey.self) var aiClient
    
    private(set) var isStreaming: Bool = false
    
    init() {}
    
    func send(_ message: String, in chat: Chat) async throws {
        guard !message.isEmpty else { return  }
        
        try await saveUserMessage(message, chatId: chat.id)
        let aiMessage = try await createAiMessage(chatId: chat.id)
        
        isStreaming = true
        let stream = await aiClient.genarate(context: message)
        
        var introduction: Block?
        var foreign: Block?
        var native: Block?
        var conclusion: Block?
        for try await response in stream {
            // 導入
            if let content = response.introduction?.content {
                if var introduction, let newContetnt = response.introduction?.content {
                    introduction.content = newContetnt
                    try await update(introduction)
                } else {
                    let block: Block = .init(id: UUID(), messageId: aiMessage.id, type: .plainText, content: content)
                    try await add(block)
                    introduction = block
                }
            }
            
            // 結果
            if let foreignContent = response.result?.foreignContent,
               let nativeContent = response.result?.nativeContent {
                if var foreign, var native {
                    foreign.content = foreignContent
                    native.content = nativeContent
                    try await update(foreign)
                    try await update(native)
                } else {
                    let newForeign: Block = .init(id: UUID(), messageId: aiMessage.id, type: .codeForeign, content: foreignContent)
                    let newNative: Block = .init(id: UUID(), messageId: aiMessage.id, type: .codeNative, content: nativeContent)
                    try await add(newForeign)
                    try await add(newNative)
                    foreign = newForeign
                    native = newNative
                }
            }
            
            // 結論
            if let content = response.conclusion?.content {
                if var conclusion, let newContetnt = response.conclusion?.content {
                    conclusion.content = newContetnt
                    try await update(conclusion)
                } else {
                    let block: Block = .init(id: UUID(), messageId: aiMessage.id, type: .plainText, content: content)
                    try await add(block)
                    conclusion = block
                }
            }
        }
        isStreaming = false
        print("done")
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
    
    private func update(_ block: Block) async throws {
        try await blockRepository.update(block)
    }
    
    private func add(_ block: Block) async throws {
        try await blockRepository.add(block)
    }
}
