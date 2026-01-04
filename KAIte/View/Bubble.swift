//
//  Bubble.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/04.
//

import SwiftUI
import MarkdownUI





struct JapaneseAidBubble: View {
    let englishText: String
    
    var body: some View {
        // ダミー翻訳
        let translation = "これは翻訳や注釈です: \(englishText)"
        Text(translation)
            .padding(8)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(8)
            .padding(.horizontal)
    }
}
