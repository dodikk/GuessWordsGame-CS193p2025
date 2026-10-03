//
//  Animation+GameApp.swift
//  GuessColorsLecture
//
//  Created by dodd on 30.09.2026.
//

import SwiftUI

extension Animation
{
    private static let common    = Animation.bouncy
    //
    // Slow for debug
    // private static let common    = Animation.easeInOut(duration: 3)
    
    public  static let guess     = common
    public  static let restart   = common
    public  static let selection = common
}
