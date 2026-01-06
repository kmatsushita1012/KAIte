//
//  AIStreamBubble.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//


import SwiftUI
import MarkdownUI
import SQLiteData
import Translation
import Sharing


// MARK: - AIBubble
struct AIStreamBubble: View {
    var blocks: [Block]
    
    init(_ blocks: [Block]) {
        self.blocks = blocks
    }
    
    var body: some View {
        HStack{
            VStack(alignment: .leading){
                ForEach(blocks){ block in
                    switch block.kind {
                    case .plain:
                        PlainContentView(block)
                    case .artifact:
                        ArtifactContentView(block, isEnableTranslation: false)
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
