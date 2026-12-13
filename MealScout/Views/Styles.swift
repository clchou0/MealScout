//
//  Styles.swift
//  MealScout
//
//  Created by CLChou on 2026/9/25.
//

import SwiftUI

let serifFont: Font =
    .system(size: 20, weight: .bold, design: .serif)

extension Text {
    func dimText() -> some View {
        self
            .foregroundStyle(.secondary)
    }
}

struct IconButtonStyle: ButtonStyle {
    var tint: Color = .accentColor
    var size: CGFloat = 36

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.45, weight: .bold))   // icon scales with the square
            .foregroundStyle(tint)
            .frame(width: size, height: size)                    // same square for every button
            .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: size * 0.28))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == IconButtonStyle {
    static var icon: IconButtonStyle { IconButtonStyle() }
    static func icon(_ tint: Color) -> IconButtonStyle { IconButtonStyle(tint: tint) }
}

