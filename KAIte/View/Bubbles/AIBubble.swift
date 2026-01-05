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
    let message: Message
    var translations: [String: String] = [:]
    @ObservationIgnored
    @Shared
    var isStreaming: Bool
    
    @ObservationIgnored
    @Dependency(UserDefaultClientKey.self) var userDefaultClient
    
    init(_ message: Message, isStreaming: Shared<Bool>){
        self.message = message
        self._isStreaming = isStreaming
    }
    
    var isTranslationAvailable: Bool {
        !userDefaultClient.isSimulator
    }
    
}


// MARK: - AIBubble
struct AIBubble: View {
    let viewModel: AIBubbleViewModel
    
    @State var isCopied = false
    @State var nativeContent: String?
    
    var body: some View {
        VStack(alignment: .leading){
            Markdown("\(viewModel.message.content)")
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

                Button(action: {
                    isCopied = true
                    UIPasteboard.general.string = configuration.content
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        isCopied = false
                    }
                }) {
                    Image(systemName: "clipboard")
                        .foregroundColor(isCopied ? .green : .primary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemGray6)) // Added background for better visibility
            .cornerRadius(8)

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
            .background(Color(.secondarySystemBackground)) // Added background for code block

            Divider()

            Group {
                if let nativeContent {
                    Text(nativeContent)
                        .font(.system(.body, design: .monospaced))
                        .lineSpacing(0.25)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    EmptyView()
                }
            }
        }
        .translationTask { session in
            guard viewModel.isTranslationAvailable else {
                print("翻訳サービスが利用できません")
                return
            }
            guard let response = try? await session.translate(configuration.content) else { return }
            nativeContent = response.targetText
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .markdownMargin(top: .zero, bottom: .em(0.8))
    }
}
