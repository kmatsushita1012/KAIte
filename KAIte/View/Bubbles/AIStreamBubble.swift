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
    var content: String
    
    var body: some View {
        VStack(alignment: .leading){
            Markdown("\(content)")
            .markdownBlockStyle(\.codeBlock) {
                codeBlock($0)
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
                .foregroundColor(.primary)
                .disabled(true)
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
