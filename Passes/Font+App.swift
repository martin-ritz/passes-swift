//
//  Font+App.swift
//  Passes
//
//  Created by Martin Ritz on 27.11.2026.
//

import SwiftUI

extension Font {
    static let appLargeTitle = Font.custom("Archivo-Bold", size: 34, relativeTo: .largeTitle)
    static let appDisplay = Font.custom("Archivo-Bold", size: 28, relativeTo: .title)
    static let appTitle = Font.custom("Archivo-Bold", size: 22, relativeTo: .title2)
    static let appTitleRegular = Font.custom("Archivo-Regular", size: 22, relativeTo: .title2)
    static let appHeadline = Font.custom("Archivo-SemiBold", size: 17, relativeTo: .headline)
    static let appBody = Font.custom("Archivo-Regular", size: 17, relativeTo: .body)
    static let appBodyMedium = Font.custom("Archivo-Medium", size: 17, relativeTo: .body)
    static let appLabel = Font.custom("Archivo-SemiBold", size: 14, relativeTo: .subheadline)
    static let appCaption = Font.custom("Archivo-Medium", size: 13, relativeTo: .caption)
    static let appSubheadline = Font.custom("Archivo-Regular", size: 15, relativeTo: .subheadline)
    static let appSubheadlineBold = Font.custom("Archivo-SemiBold", size: 15, relativeTo: .subheadline)
    static let appFootnote = Font.custom("Archivo-Regular", size: 13, relativeTo: .footnote)
    static let appCaptionBold = Font.custom("Archivo-SemiBold", size: 12, relativeTo: .caption)
}
