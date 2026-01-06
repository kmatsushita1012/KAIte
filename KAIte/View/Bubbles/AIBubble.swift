//
//  AIBubble.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import MarkdownUI
import SQLiteData
import Translation
import Sharing

@Observable
final class AIBubbleViewModel {
    var translations: [String: String] = [:]
    
    @ObservationIgnored
    @FetchOne var message: Message
    
    @ObservationIgnored
    @FetchAll var blocks: [Block]
    
    @ObservationIgnored
    @Shared
    var isStreaming: Bool
    
    @ObservationIgnored
    @Dependency(UserDefaultClientKey.self) var userDefaultClient
    
    init(_ message: Message, isStreaming: Shared<Bool>){
        self._message = FetchOne(wrappedValue: message, Message.where{ $0.id.eq(message.id) })
        self._isStreaming = isStreaming
        self._blocks = FetchAll(Block.where{ $0.messageId.eq(message.id) }.order{ $0.createdAt.asc() })
    }
    
    var isTranslationAvailable: Bool {
        !userDefaultClient.isSimulator
    }
    
    
    
}


// MARK: - AIBubble
struct AIBubble: View {
    let viewModel: AIBubbleViewModel
    
    init(_ viewModel: AIBubbleViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        HStack{
            VStack(alignment: .leading){
                ForEach(viewModel.blocks){ block in
                    switch block.kind {
                    case .plain:
                        PlainContentView(block)
                    case .artifact:
                        ArtifactContentView(block)
                    }
                }
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(26)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
    }
}
 
