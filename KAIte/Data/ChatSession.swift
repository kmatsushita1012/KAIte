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
    func create() async
    func reload() async
    func send(_ message: String, in chat: Chat) async throws -> AsyncThrowingStream<String, Error>
}

actor ChatSession: ChatSessionProtocol {
    @Dependency(ChatRepositoryKey.self) var chatRepository
    @Dependency(MessageRepositoryKey.self) var messageRepository
    @Dependency(FoundationModelClientKey.self) var foundationModel
    
    private(set) var isStreaming: Bool = false
    
    init() {}
    
    func create() async {
        await foundationModel.reset()
    }
    
    func reload() async {
        await foundationModel.reset()
    }
    
    func send(_ message: String, in chat: Chat) async throws -> AsyncThrowingStream<String, Error> {
        var chat = chat
        guard !message.isEmpty else { throw SomeError.unknown  }
        
        try await saveUserMessage(message, chatId: chat.id)
        
        
        isStreaming = true
        Task{
            let exist = try await chatRepository.exist(id: chat.id)
            if !exist {
//                let result = try await foundationModel.title(message)
                chat.title = message
                
                try await chatRepository.add(chat)
            } else {
                chat.lastUpdated = Date()
                try await chatRepository.update(chat)
            }
        }
        
        return AsyncThrowingStream { continuation in
               Task {
                   do {
                       let stream = await foundationModel.chat(context: message)
                       var content: String = ""
                       for try await response in stream {
                           content = response
                           continuation.yield(response)
                       }
                       try await createAiMessage(chatId: chat.id, content: content)
                       continuation.finish()
                       isStreaming = false
                   } catch {
                       continuation.finish(throwing: error)
                       isStreaming = false
                   }
               }
           }
    }
    
    private func saveUserMessage(_ text: String, chatId: Chat.ID) async throws {
        try await messageRepository.add(Message(id: UUID(), chatId: chatId, role: .user, content: text))
    }
    
    private func createAiMessage(chatId: Chat.ID, content: String) async throws  {
        let message = Message(id: UUID(), chatId: chatId, role: .ai, content: content)
        try await messageRepository.add(message)
    }
    
    private func updateAiMessage(_ message: Message) async throws {
        try await messageRepository.update(message)
    }
}

enum SomeError: Error {
    case unknown
}
