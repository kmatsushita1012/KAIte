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
    
    let message: Message
    
    init(_ message: Message){
        self.message = message
    }
}

struct UserBubble: View {
    let viewModel: UserBubbleViewModel
    
    var body: some View {
        HStack {
            Spacer()
            VStack{
                Markdown(viewModel.message.content)
            }
            .padding(8)
            .background(Color.green.opacity(0.2))
            .cornerRadius(8)
        }
    }
}
