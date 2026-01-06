//
//  CopyButton.swift
//  KAIte
//
//  Created by 松下和也 on 2026/01/06.
//

import SwiftUI

struct CopyButton: View {
    let text: String
    @State var isCopied: Bool = false
        
    init(target text: String) {
        self.text = text
    }
    
    var body: some View {
        if isCopied {
            Text("コピー済")
                .font(.system(.caption, design: .monospaced))
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        Image(systemName: "clipboard")
            .foregroundColor(isCopied ? .green : .primary)
            .imageScale(.large)
            .onTapGesture {
                withAnimation{
                    isCopied = true
                }
                UIPasteboard.general.string = text
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    withAnimation{
                        isCopied = false
                    }
                }
            }
    }
}
