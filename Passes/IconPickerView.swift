//
//  IconPickerView.swift
//  Passes
//
//  Created by Martin Ritz on 29.11.2026.
//

import SwiftUI

struct IconPickerView: View {
    @Binding var iconName: String
    var color: Color = .appBlue
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.adaptive(minimum: 52))]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Button {
                        iconName = ""
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(color)
                                .frame(width: 10, height: 10)
                                .frame(width: 52, height: 52)
                                .background(iconName.isEmpty ? color.opacity(0.16) : Color.secondary.opacity(0.08),
                                            in: RoundedRectangle(cornerRadius: 12))
                            Text("No icon")
                        }
                    }
                    .buttonStyle(.plain)

                    ForEach(IconGroup.all, id: \.name) { group in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(group.name)
                                .font(.appSubheadlineBold)
                                .foregroundStyle(.secondary)

                            LazyVGrid(columns: columns, spacing: 8) {
                                ForEach(group.icons, id: \.self) { icon in
                                    Button {
                                        iconName = icon
                                        dismiss()
                                    } label: {
                                        Image(systemName: icon)
                                            .font(.title3)
                                            .foregroundStyle(iconName == icon ? color : .primary)
                                            .frame(width: 52, height: 52)
                                            .background(iconName == icon ? color.opacity(0.16) : Color.secondary.opacity(0.08),
                                                        in: RoundedRectangle(cornerRadius: 12))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(24)
            }
            .navigationTitle("Icon")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    IconPickerView(iconName: .constant("cart"), color: Color(hex: "#B42318"))
}
