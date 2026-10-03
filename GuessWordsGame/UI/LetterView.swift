//
//  LetterView.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import SwiftUI

public struct LetterView<TIndicatorView>: View
where TIndicatorView: View
{
    public typealias TIndicatorViewBuilder = () -> TIndicatorView
    
    // MARK: Data In
    public let symbol: String?
    
    // MARK: Data In
    @ViewBuilder
    public let indicatorView: TIndicatorViewBuilder
    
    
    // MARK: Data belongs to me
    private let pegShape = RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
    
    // MARK: - body
    public var body: some View
    {
        if let validSymbol = symbol
        {
            // pegPlaceholderViewWithStroke(.clear)
            missingPegPlaceholderView
                .overlay
                {
                    // overlay to avoid jumps during input and transition
                    happyPathView(validSymbol)
                }
        }
        else
        {
            missingPegPlaceholderView
        }
    } // var body
    
    @ViewBuilder
    private func happyPathView(_ validSymbol: String) -> some View
    {
        VStack(spacing: 0)
        {
            Text(validSymbol).flexibleSystemFont()
            
            indicatorView()
        }
        .frame(
              // align content vertically without extra spacers
              width    : .infinity
            , height   : .infinity
            , alignment: .topLeading
        )
    }
    
    @ViewBuilder
    private var missingPegPlaceholderView: some View
    {
        pegPlaceholderViewWithStroke(.gray)
    }
    
    @ViewBuilder
    private func pegPlaceholderViewWithStroke(_ strokeColor: Color) -> some View
    {
        pegShape
            .strokeBorder(.gray)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview
{
    let indicatorShape = Circle()
        .frame(
              width: 15
            , height: 15
        )
        .padding(.bottom, 5)
    
    let oldIndicatorShape = Circle()
        .frame(
              minWidth: 10
            , idealWidth: 20
            , maxWidth: 40
            , minHeight: 10
            , idealHeight: 20
            , maxHeight: 40
          )
        .padding(.bottom, 5)
    
    LetterView(symbol: "A")
    {
        indicatorShape.foregroundColor(.green)
    }
    .background(in: Rectangle())
//    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "Q")
    {
        indicatorShape.foregroundColor(.clear)
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "C")
    {
        EmptyView()
    }
    .background(in: Rectangle())
//    .backgroundStyle(.pink)
    .padding()

    LetterView(symbol: nil)
    {
        oldIndicatorShape.foregroundColor(.green)
    }
    .padding()
    
    LetterView(symbol: "T")
    {
        oldIndicatorShape.foregroundColor(.yellow)
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "X")
    {
        oldIndicatorShape.foregroundColor(.red)
    }
    .background(in: Rectangle())
//    .backgroundStyle(.cyan)
    .padding()
    
    LetterView(symbol: "XYZ")
    {
        indicatorShape.foregroundColor(.red)
    }
    .background(in: Rectangle())
    .backgroundStyle(.cyan)
    .padding()
}
