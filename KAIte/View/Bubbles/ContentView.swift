//
//  ContentView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/06.
//

import SwiftUI
import MarkdownUI
import Translation
import Dependencies

struct PlainContentView: View {
    let block: Block
    
    init(_ block: Block) {
        self.block = block
    }
    
    var body: some View {
        Markdown("\(block.content)")
            .relativeLineSpacing(.em(0.25))
            .markdownTextStyle {
                FontFamilyVariant(.monospaced)
                FontSize(.em(0.85))
            }
    }
}


struct ArtifactContentView: View {
    let block: Block
    @State var isCopied = false
    @State var nativeContent: String?
    @State var sourceLanguage: String?
    let isEnableTranslation: Bool
    
    init(_ block: Block, isEnableTranslation: Bool = true) {
        @Dependency(UserDefaultClientKey.self) var userDefault
        
        self.block = block
        self.isEnableTranslation = isEnableTranslation && !userDefault.isSimulator
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // 本文
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    if let sourceLanguage {
                        Text(sourceLanguage)
                            .font(.system(.caption, design: .monospaced))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    CopyButton(target: block.content)
                }
                
                Markdown(block.content)
                    .textSelection(.enabled)
                    .relativeLineSpacing(.em(0.25))
                    .markdownTextStyle {
                        FontFamilyVariant(.monospaced)
                        FontSize(.em(0.85))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // 翻訳（nativeContent がある場合）
            if let nativeContent, !nativeContent.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("翻訳")
                            .font(.system(.caption, design: .monospaced))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        Spacer()
                        CopyButton(target: nativeContent)
                    }
                    
                    Markdown(nativeContent)
                        .relativeLineSpacing(.em(0.25))
                        .markdownTextStyle {
                            FontFamilyVariant(.monospaced)
                            FontSize(.em(0.85))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .translationTask{ session in
            guard isEnableTranslation else { return }
            let result = try? await session.translate(block.content)
            nativeContent = result?.targetText
            sourceLanguage = session.sourceLanguage?.maximalIdentifier
        }
    }
}

#Preview {
    ArtifactContentView(.init(id: UUID(), messageId: UUID(), kind: .artifact, content: "", createdAt: .now))
}
