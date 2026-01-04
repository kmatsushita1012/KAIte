//
//  AIBubble.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import MarkdownUI
import SQLiteData

@Observable
@MainActor
final class AIBubbleViewModel {
    
    let message: Message
    
    @ObservationIgnored
    @FetchAll
    var blocks: [Block]
    
    init(_ message: Message){
        self.message = message
        self._blocks = FetchAll(Block.where{ $0.messageId.eq(message.id) })
    }
}


// MARK: - AIBubble
struct AIBubble: View {
    let viewModel: AIBubbleViewModel
    
    var body: some View {
        VStack(alignment: .leading){
            ForEach(viewModel.blocks){ block in
                switch block.type {
                case .plainText:
                    Markdown("\(block.content)")
                        .markdownBlockStyle(\.codeBlock) {
                            codeBlock($0)
                        }
                case .codeNative, .codeForeign:
                    Markdown("""
                        ```
                        \(block.content)
                        ```
                        """)
                        .markdownBlockStyle(\.codeBlock) {
                            codeBlock($0)
                        }
                }
                
            }
        }
        .padding(8)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
        .textSelection(.enabled)
    }
    
    @ViewBuilder
     private func codeBlock(_ configuration: CodeBlockConfiguration) -> some View {
         VStack(spacing: 0) {
            HStack {
                Text(configuration.language ?? "plain text")
                 .font(.system(.caption, design: .monospaced))
                 .fontWeight(.semibold)
                 .foregroundColor(.primary)
                Spacer()

                Image(systemName: "clipboard")
                .onTapGesture {
                    print("coppied!")
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            Divider()

            VStack(alignment: .leading, spacing: 0) {
               configuration.label
                   .relativeLineSpacing(.em(0.25))
                   .markdownTextStyle {
                       FontFamilyVariant(.monospaced)
                       FontSize(.em(0.85))
                   }
                   .fixedSize(horizontal: false, vertical: true)
                   .frame(maxWidth: .infinity, alignment: .leading)
                   .padding()
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
       }
       .background(Color(.secondarySystemBackground))
       .clipShape(RoundedRectangle(cornerRadius: 8))
       .markdownMargin(top: .zero, bottom: .em(0.8))
     }
}
