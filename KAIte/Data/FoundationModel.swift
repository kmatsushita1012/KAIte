//
//  FoundationModel.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import FoundationModels
import Dependencies

enum AIClientKey: DependencyKey {
    static let liveValue: AIClientProtocol = AIClient()
}

protocol AIClientProtocol: Sendable {
    func genarate(context: String) -> AsyncThrowingStream<[GeneratedBlock.PartiallyGenerated], Error>
}


struct AIClient: AIClientProtocol {
    
    private let session = LanguageModelSession(instructions: systemPrompt)
    
    /// ストリーミングで ChatBlock を生成
    func genarate(context: String) -> AsyncThrowingStream<[GeneratedBlock.PartiallyGenerated], Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    // FoundationModel からストリーム取得
                    let stream = session.streamResponse(to: context, generating: [GeneratedBlock].self)
                    
                    for try await generatedBlocks in stream {
                        continuation.yield(generatedBlocks.content)
                    }
                    
                    continuation.finish()
                    
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
