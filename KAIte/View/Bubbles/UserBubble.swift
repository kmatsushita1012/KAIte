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
@MainActor
final class UserBubbleViewModel {
    @ObservationIgnored
    @Dependency(BlockRepositoryKey.self) var repository
    
    let message: Message
    
    @ObservationIgnored
    @FetchAll
    var blocks: [Block]
    
    init(_ message: Message){
        self.message = message
        self._blocks = FetchAll(Block.where{ $0.messageId.eq(message.id) })
    }
}

struct UserBubble: View {
    let viewModel: UserBubbleViewModel
    
    var body: some View {
        HStack {
            Spacer()
            VStack{
                ForEach(viewModel.blocks){ block in
                    Markdown(block.content)
                }
            }
            .padding(8)
            .background(Color.green.opacity(0.2))
            .cornerRadius(8)
        }
    }
}
