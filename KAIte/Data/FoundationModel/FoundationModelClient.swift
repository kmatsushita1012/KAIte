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
    func genarate(context: String) -> AsyncThrowingStream<Response.PartiallyGenerated, Error>
}


struct FoundationModelClient: FoundationModelClientProtocol {
    
    private let session = LanguageModelSession(instructions: PromptGuide.systemPrompt)
    
    /// ストリーミングで ChatBlock を生成
    func genarate(context: String) -> AsyncThrowingStream<Response.PartiallyGenerated, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    // FoundationModel からストリーム取得
                    let stream = session.streamResponse(to: context, generating: Response.self)
                    
                    for try await response in stream {
                        continuation.yield(response.content)
                    }
                    
                    continuation.finish()
                    
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
