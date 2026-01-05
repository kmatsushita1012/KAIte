//
//  Repository.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SQLiteData

// MARK: - ChatRepository

enum ChatRepositoryKey: DependencyKey {
    static let liveValue: ChatRepositoryProtocol = ChatRepository()
}

protocol ChatRepositoryProtocol: Sendable {
    func add(_ chat: Chat) async throws
    func update(_ chat: Chat) async throws
    func delete(_ id: Chat.ID) async throws
    func exist(id: Chat.ID) async throws -> Bool
}

struct ChatRepository: ChatRepositoryProtocol {
    
    @Dependency(\.defaultDatabase) private var database

    func add(_ chat: Chat) async throws {
        let draft = Chat.Draft(
            id: chat.id,
            title: chat.title,
            lastUpdated: chat.lastUpdated
        )
        try await database.write { db in
            _ = try Chat.insert { draft }
                .execute(db)
        }
    }

    func update(_ chat: Chat) async throws {
        try await database.write { db in
            _ = try Chat.update(chat)
                .execute(db)
        }
    }

    func delete(_ id: Chat.ID) async throws {
        try await database.write { db in
            _ = try Chat.find(id)
                .delete()
                .execute(db)
        }
    }
    
    func exist(id: Chat.ID) async throws -> Bool {
        let result = try await database.read { db in
            try Chat.where{ $0.id.eq(id) }.fetchOne(db)
        }
        return result != nil
    }
}

// MARK: - MessageRepository
enum MessageRepositoryKey: DependencyKey {
    static let liveValue: MessageRepositoryProtocol = MessageRepository()
}


protocol MessageRepositoryProtocol: Sendable {
    func add(_ message: Message) async throws
    func update(_ message: Message) async throws
    func delete(_ id: Message.ID) async throws
}

struct MessageRepository: MessageRepositoryProtocol {
    
    @Dependency(\.defaultDatabase) private var database

    func add(_ message: Message) async throws {
        let draft = Message.Draft(
            id: message.id,
            chatId: message.chatId,
            role: message.role,
            content: message.content
        )
        try await database.write { db in
            _ = try Message.insert { draft }
                .execute(db)
        }
    }

    func update(_ message: Message) async throws {
        try await database.write { db in
            _ = try Message.update(message)
                .execute(db)
        }
    }

    func delete(_ id: Message.ID) async throws {
        try await database.write { db in
            _ = try Message.find(id)
                .delete()
                .execute(db)
        }
    }
}
