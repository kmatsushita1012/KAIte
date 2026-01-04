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
}

enum Role: String, Entity, QueryBindable {
    case user
    case ai
}


@Table
struct Block: Entity, Identifiable {
    let id: UUID
    let messageId: Message.ID
    var type: BlockType
    var content: String
}

@Generable()
enum BlockType: String, Entity, QueryBindable {
    case plainText      // 普通の文章／説明
    case codeForeign    // AI生成外国語
    case codeNative   // 英文に対応するネイティブ語翻訳
}
