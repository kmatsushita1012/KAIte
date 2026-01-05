//
//  FoundationModelClient.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import FoundationModels
import Dependencies
import Foundation

enum FoundationModelClientKey: DependencyKey {
    static let liveValue: FoundationModelClientProtocol = FoundationModelClient()
}

protocol FoundationModelClientProtocol: Sendable {
    func chat(context: String) async -> AsyncThrowingStream<String, Error>
    func title(_ context: String) async throws -> String
    func reset() async
}


actor FoundationModelClient: FoundationModelClientProtocol {
    @Dependency(UserDefaultClientKey.self) var userDefaultClient: UserDefaultClientProtocol
    
    private var session: LanguageModelSession
    
    private var isAvailable: Bool
    
    init(){
        let model = Self.makeModel()
        session = .init(model: model, instructions: PromptGuide.chatSystemPrompt)
        isAvailable = {
            switch model.availability {
            case .available, .unavailable(.modelNotReady):
                return true
            case .unavailable(_):
                return false
            }
        }()
    }
    
    /// ストリーミングで ChatBlock を生成
    func chat(context: String) async -> AsyncThrowingStream<String, Error> {
        resetIfNeeded()
        return AsyncThrowingStream { continuation in
            Task {
                func streamOnce(using session: LanguageModelSession) async throws {
                    if !isAvailable {
                        let text = """
                            この端末ではApple Intelligenceが利用できません。
                            対応している端末の場合はApple Intelligenceを有効にしてください
                            """
                        var current = ""
                                    
                        for char in text {
                            current.append(char)
                            try await Task.sleep(nanoseconds: 30_000_000) // 0.3秒
                            continuation.yield(current)
                        }
                        return
                    }
                    if session.isResponding { return }
                    
                    let stream = session.streamResponse(to: context, generating: Output.self)
                    for try await partial in stream {
                        continuation.yield(partial.content.text)
                    }
                }
                
                do {
                    try await streamOnce(using: session)
                    continuation.finish()
                } catch LanguageModelSession.GenerationError.exceededContextWindowSize {
                    // 履歴圧縮して新しいセッションで再開
                    reset(previous: session)
                    do {
                        try await streamOnce(using: session)
                        continuation.finish()
                    } catch {
                        continuation.finish(throwing: error)
                    }
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
    
    func title(_ context: String) async throws -> String {
        let session = LanguageModelSession(model: Self.makeModel(), instructions: PromptGuide.titleSystemPrompt)
        let result = try await session.respond(to: context)
        return result.content
    }
    
    private func resetIfNeeded() {
        if session.transcript.last?.description.contains("sorry") ?? false {
            reset(previous: session)
        }
    }
    
    func reset() {
        self.session = LanguageModelSession(model: Self.makeModel(), instructions: PromptGuide.chatSystemPrompt)
    }
    
    private func reset(previous session: LanguageModelSession) {
        let allEntries = session.transcript
        var condensedEntries = [Transcript.Entry]()

        // 最初の指示は必ず保持
        if let firstEntry = allEntries.first {
            condensedEntries.append(firstEntry)
        }
        // 最新のユーザー入力・AI応答だけ保持
        if allEntries.count > 1, let lastEntry = allEntries.last {
            condensedEntries.append(lastEntry)
        }

        let condensedTranscript = Transcript(entries: condensedEntries)
        self.session = LanguageModelSession(model: Self.makeModel(), transcript: condensedTranscript)
    }
    
    private static func makeModel() -> SystemLanguageModel {
        .init(useCase: .general, guardrails: .permissiveContentTransformations)
    }
}

@Generable
struct Output: Entity {

    @Guide(description: PromptGuide.supportGuide)
    let support: String?
    
    @Guide(description: PromptGuide.artifactGuide)
    let artifact: String?
}

extension Output.PartiallyGenerated {
    var text: String {
        let supportText = support ?? ""
        let artifactText = artifact ?? ""
        let codeBlock = artifactText.isEmpty ? "" : """
        ```
        \(artifactText)
        ```
        """
        return """
        \(supportText) 
        \(codeBlock)
        """
    }
    
}
