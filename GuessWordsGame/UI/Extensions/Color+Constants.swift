//
//  Color+Constants.swift
//  GuessColorsLecture
//
//  Created by dodd on 24.06.2026.
//

import SwiftUI

extension Color
{
    static func gray(_ brightness: CGFloat) -> Color
    {
        return Color(
              hue       : 148/360
            , saturation: 0
            , brightness: brightness
        )
    }
}
