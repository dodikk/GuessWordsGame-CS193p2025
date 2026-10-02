//
//  View+FontScale.swift
//  GuessColorsLecture
//
//  Created by dodd on 30.09.2026.
//

import SwiftUI

extension View
{
    func flexibleSystemFont(
          minSize: CGFloat = 9
        , maxSize: CGFloat = 120
    ) -> some View
    {
        return self.font(.system(size: maxSize)).minimumScaleFactor(minSize/maxSize)
    }
}
