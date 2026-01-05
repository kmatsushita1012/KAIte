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
}

@Table struct Message: Entity, Identifiable {
    let id: UUID
    let chatId: Chat.ID
    let role: Role
    var content: String
}

enum Role: String, Entity, QueryBindable {
    case user
    case ai
}
