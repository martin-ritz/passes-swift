//
//  CodeTypeList.swift
//  Passes
//
//  Created by Martin Ritz on 06.12.2026.
//

import SwiftUI

struct CodeTypeList: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(CodeOption.all) { option in
                Button {
                    selection = option.id
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: option.symbol)
                            .foregroundStyle(Color.appBlue)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.label)
                            Text(option.hint)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if option.id == selection {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.appBlue)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Code type")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    CodeTypeList(selection: .constant("ean13"))
}
