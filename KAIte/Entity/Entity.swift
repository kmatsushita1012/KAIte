//
//  Entity.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/03.
//

import Foundation
import SQLiteData
import FoundationModels

typealias Entity = Sendable & Equatable & Hashable & Codable

@Table
struct Chat: Entity & Identifiable {
    let id: UUID
    var title: String
    var lastUpdated: Date
    let createdAt: Date
}

@Table struct Message: Entity, Identifiable {
    enum Role: String, Entity, QueryBindable {
        case user
        case ai
    }
    
    let id: UUID
    let chatId: Chat.ID
    let role: Role
    let createdAt: Date
}


@Table struct Block: Entity, Identifiable {
    enum Kind: String, Entity, QueryBindable {
        case plain
        case artifact
    }
    
    let id: UUID
    let messageId: Message.ID
    let kind: Kind
    var content: String
    let createdAt: Date
}
