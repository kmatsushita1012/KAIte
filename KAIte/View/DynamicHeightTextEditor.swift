//
//  DynamicHeightTextEditor.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/06.
//

import SwiftUI

struct DynamicHeightTextEditor: View {
    @Binding var text: String
    let placeholder: String
    let maxHeight: CGFloat
    
    var body: some View {
        ZStack(alignment: .leading) {
            // プレースホルダー
            HStack {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray)
                        
                } else {
                    Text(text)
                }
                Spacer(minLength: 0)
            }
            .allowsHitTesting(false)
            .foregroundColor(.clear)
            .padding(.horizontal, 5)
            .padding(.vertical, 10)
            .background(
                TextEditor(text: $text).offset(y: 1.8)
                    .scrollContentBackground(Visibility.hidden)
            )
        }
        .frame(minHeight: 52, maxHeight: maxHeight) // テキストエディタの最大サイズを設定する
        .fixedSize(horizontal: false, vertical: true) // テキストエディタの最大サイズを設定する
        .onAppear {
            UITextView.appearance().backgroundColor = .clear // TextEditor の背景色を clear にする
        }
        .onDisappear {
            UITextView.appearance().backgroundColor = nil
        }
    }
}

