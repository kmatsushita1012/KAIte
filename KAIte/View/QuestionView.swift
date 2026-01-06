//
//  QuestionView.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/06.
//

import SwiftUI

struct QuestionListView: View {
    private let questions: [Question] = [
        .notGeneratedForeign,
        .notAvailableTranslation
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(questions.indices, id: \.self) { index in
                    item(questions[index])
                }
            }
            .navigationTitle("よくある質問")
        }
    }
    
    @ViewBuilder
    private func item(_ question: Question) -> some View {
        NavigationLink {
            QuestionDetailView(question: question)
        } label: {
            Text(question.question)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
    }
}

struct QuestionDetailView: View {
    let question: Question
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(question.question)
                    .font(.headline)
                
                Text(question.answer)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle("詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct Question: Sendable {
    let question: String
    let answer: String
}

extension Question {
    static let notGeneratedForeign: Self = .init(
        question: """
            指定した言語で文章が生成されません。
            """,
        answer: """
            AIが正しく解釈できない場合があります。「英語で本文を作成してください"」などのように強調した指示を与えてみて下さい
            """
    )
    
    static let notAvailableTranslation: Self = .init(
        question: """
            翻訳が利用できません。
            """,
        answer: """
            翻訳マシンが文章を正しく解釈できない場合があります。もう一度お試しください。
            また初めて扱う言語では、言語データのダウンロードが必要になります。（日本語を含む）
            ダウンロード画面のポップアップが表示された場合は、必要な言語をダウンロードして下さい。
            """
    )
}
