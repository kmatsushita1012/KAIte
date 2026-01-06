//
//  UserBubble.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import MarkdownUI
import Dependencies
import SQLiteData

@Observable
final class UserBubbleViewModel {
    @ObservationIgnored
    @FetchOne var message: Message
    
    @ObservationIgnored
    @FetchAll var blocks: [Block]
    
    init(_ message: Message){
        self._message = FetchOne(wrappedValue: message, Message.where{ $0.id.eq(message.id) })
        self._blocks = FetchAll(Block.where{ $0.messageId.eq(message.id) }.order{ $0.createdAt.asc() })
    }
}

struct UserBubble: View {
    let viewModel: UserBubbleViewModel
    
    init(_ viewModel: UserBubbleViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        HStack {
            Spacer()
            VStack{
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
            .background(Color.green.opacity(0.2))
            .cornerRadius(26)
        }
    }
}
