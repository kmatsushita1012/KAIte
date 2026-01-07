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
    func stop() async throws
    func send(_ message: String, in chat: Chat) async throws -> AsyncThrowingStream<[Block], Error>
}

actor ChatSession: ChatSessionProtocol {
    @Dependency(ChatRepositoryKey.self) var chatRepository
    @Dependency(MessageRepositoryKey.self) var messageRepository
    @Dependency(BlockRepositoryKey.self) var blockRepository
    @Dependency(FoundationModelClientKey.self) var foundationModel
    
    private(set) var isStreaming: Bool = false
    private var task: Task<Void, Error>?
    
    private var blocks: [Block] = []
    private var message: Message?
    
    init() {}
    
    func create() async {
        await foundationModel.reset()
    }
    
    func reload() async {
        await foundationModel.reset()
    }
    
    func send(_ text: String, in chat: Chat) async throws -> AsyncThrowingStream<[Block], Error> {
        var chat = chat
        guard !text.isEmpty else { throw SomeError.unknown  }
        
        try await saveUserMessage(text, chatId: chat.id)
        
        
        isStreaming = true
        Task{
            let exist = try await chatRepository.exist(id: chat.id)
            if !exist {
                chat.title = text
                try await chatRepository.add(chat)
            } else {
                chat.lastUpdated = Date()
                try await chatRepository.update(chat)
            }
        }
        
        let stream =  AsyncThrowingStream { continuation in
            task = Task {
                do {
                    let message = Message(id: UUID(), chatId: chat.id, role: .ai, createdAt: .now)
                    self.message = message
                    let messageId = message.id
                    let stream = await foundationModel.chat(context: text)
                    var buffer: String = ""
                    blocks = []
                    for try await response in stream {
                        try Task.checkCancellation()
                        let new = extractNewPart(response, from: buffer)
                        buffer = response
                        let lines = splitLinesAndDetectKind(new)
                        
                        for line in lines {
                            // nil の場合は last の kind を引き継ぐ、last がなければ .plain
                            let kind = line.kind ?? blocks.last?.kind ?? .plain
                            if blocks.isEmpty {
                                blocks.append(Block(id: UUID(), messageId: messageId, kind: kind, content: "", createdAt: .now))
                            }
                            let lastIndex = blocks.count - 1
                            
                            if  blocks[lastIndex].kind == kind {
                                // 前と同じ種類なら最後のBlockに追加
                                blocks[lastIndex].content += line.text
                            } else if blocks.last?.kind == .artifact, blocks[lastIndex].content.count < 15 {
                                let content = blocks[lastIndex].content + line.text
                                blocks[lastIndex] = Block(id: UUID(), messageId: messageId, kind: kind, content: content, createdAt: .now)
                            } else {
                                // 種類が変わったら新しいBlockを追加
                                let block = Block(id: UUID(), messageId: messageId, kind: kind, content: line.text, createdAt: .now)
                                blocks.append(block)
                            }
                        }
                        continuation.yield(blocks)
                    }
                    try await save()
                    continuation.finish()
                    
                } catch {
                    isStreaming = false
                    continuation.finish(throwing: error)
                }
            }
        }
        return stream
    }
    
    func stop() async throws {
        task?.cancel()
        try await save()
    }
    
    func save() async throws {
        isStreaming = false
        if let message {
            try await createAiMessage(message)
            for block in blocks {
                try await createAiBlock(block)
            }
            self.blocks = []
            self.message = nil
        }
    }
    
    // MARK: - Process Stream Text Output
    private func extractNewPart(_ newText: String, from buffer: String, ) -> String {
        let bufferCount = buffer.count
        let newCount = newText.count
        
        guard newCount > bufferCount else { return "" }
        
        let startIndex = newText.index(newText.startIndex, offsetBy: bufferCount)
        return String(newText[startIndex...])
    }
    
    private func splitLinesAndDetectKind(_ text: String) -> [(text: String, kind: Block.Kind?)] {
        let cleanedText = removeArtificialHeaders(text)
            
        let lines = splitLinesPreservingNewline(cleanedText)
        
        return lines.map { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { return (line, nil) }
            // 空行、記号だけ、数字だけ、英単語1単語だけの場合は nil
            let pattern = #"^(?!.*\p{L})([\p{P}\p{S}]+|\d+|\d+[\.\)]|[-*+])\n?$"#

            if trimmed.range(of: pattern, options: .regularExpression) != nil {
                // 記号・数字・箇条書きマーカーだけの場合
                return (line, nil)
            }
            // 日本語の文字が1文字でも含まれているか確認
            let japaneseRange = trimmed.range(of: #"[\p{Hiragana}\p{Katakana}\p{Han}]"#, options: .regularExpression)
            return (line, japaneseRange != nil ? .plain : .artifact)
        }
    }
    
    private func splitLinesPreservingNewline(_ text: String) -> [String] {
        var result: [String] = []
        var current = ""

        for char in text {
            current.append(char)
            if char == "\n" {
                result.append(current)
                current = ""
            }
        }
        if !current.isEmpty {
            result.append(current)
        }
        return result
    }
    
    private func removeArtificialHeaders(_ text: String) -> String {
        // 行頭の記号・空白を無視して「補足」「本文」で始まる行を丸ごと削除（: の有無を問わない）
        let pattern = #"^[\s\p{P}\p{S}]*?(補\s*足|本\s*文)\b.*$"#

        let regex = try! NSRegularExpression(
            pattern: pattern,
            options: [.anchorsMatchLines]
        )

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.stringByReplacingMatches(
            in: text,
            options: [],
            range: range,
            withTemplate: ""
        )
    }
    
    private func saveUserMessage(_ text: String, chatId: Chat.ID) async throws {
        let message: Message = .init(id: UUID(), chatId: chatId, role: .user, createdAt: .now)
        try await messageRepository.add(message)
        try await blockRepository.add(.init(id: UUID(), messageId: message.id , kind: .plain, content: text, createdAt: .now))
    }
    
    private func createAiMessage(_ message: Message) async throws {
        try await messageRepository.add(message)
    }
    
    private func createAiBlock(_ block: Block) async throws {
        try await blockRepository.add(block)
    }
    
    private func updateAiBlock(_ block: Block) async throws {
        try await blockRepository.update(block)
    }
}

enum SomeError: Error {
    case unknown
}
