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
    public let hideBorderOfEmpty: Bool
    
    // MARK: Data In
    public let disableWhenEmpty: Bool
    
    // MARK: Data In
    @ViewBuilder
    public let indicatorView: TIndicatorViewBuilder
    
    
    // MARK: Data belongs to me
    private let pegShape = RoundedRectangle(cornerSize: CGSize(width: 10, height: 10))
    
    
    private var shouldHideBorder: Bool
    {
        if let validSymbol = symbol
            , !validSymbol.isEmpty
        {
            return false
        }
        
        return hideBorderOfEmpty
    }
    
    public init(
          symbol: String?
        , hideBorderOfEmpty: Bool = false
        , disableWhenEmpty : Bool = false
        , @ViewBuilder indicatorView:  @escaping TIndicatorViewBuilder = { EmptyView() }
    )
    {
        self.symbol            = symbol
        self.hideBorderOfEmpty = hideBorderOfEmpty
        self.disableWhenEmpty  = disableWhenEmpty
        self.indicatorView     = indicatorView
    }
    
    // MARK: - body
    public var body: some View
    {
        if let validSymbol = symbol
            , !validSymbol.isEmpty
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
            Text(validSymbol)
                .flexibleSystemFont()
                .foregroundStyle(.primary)
            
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
        let borderColor: Color =
            self.shouldHideBorder
                ? .clear
                : .primary
        
        pegPlaceholderViewWithStroke(borderColor)
    }
    
    @ViewBuilder
    private func pegPlaceholderViewWithStroke(_ strokeColor: Color) -> some View
    {
        pegShape
            .strokeBorder(strokeColor)
            .aspectRatio(1, contentMode: .fit)
    }
}

//#Preview(traits: .swiftData)
//{
//    let indicatorShape = Circle()
//        .frame(
//              width: 15
//            , height: 15
//        )
//        .padding(.bottom, 5)
//    
//    let oldIndicatorShape = Circle()
//        .frame(
//              minWidth: 10
//            , idealWidth: 20
//            , maxWidth: 40
//            , minHeight: 10
//            , idealHeight: 20
//            , maxHeight: 40
//          )
//        .padding(.bottom, 5)
//    
//    LetterView(symbol: "A")
//    {
//        indicatorShape.foregroundColor(.green)
//    }
//    .background(in: Rectangle())
//    .padding()
//    
//    LetterView(symbol: "Q")
//    {
//        indicatorShape.foregroundColor(.clear)
//    }
//    .background(in: Rectangle())
//    .backgroundStyle(.pink)
//    .padding()
//    
//    LetterView(symbol: "C")
//    {
//        EmptyView()
//    }
//    .background(in: Rectangle())
//    .padding()
//
//    LetterView(symbol: nil)
//    {
//        oldIndicatorShape.foregroundColor(.green)
//    }
//    .padding()
//    
//    LetterView(symbol: "T")
//    {
//        oldIndicatorShape.foregroundColor(.yellow)
//    }
//    .background(in: Rectangle())
//    .backgroundStyle(.pink)
//    .padding()
//    
//    LetterView(symbol: "X")
//    {
//        oldIndicatorShape.foregroundColor(.red)
//    }
//    .background(in: Rectangle())
//    .padding()
//    
//    LetterView(symbol: "XYZ")
//    {
//        indicatorShape.foregroundColor(.red)
//    }
//    .background(in: Rectangle())
//    .backgroundStyle(.cyan)
//    .padding()
//}
