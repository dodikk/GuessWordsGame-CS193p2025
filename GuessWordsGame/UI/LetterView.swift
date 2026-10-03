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
            happyPathView(validSymbol)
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
        pegShape
            .strokeBorder(.gray)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview
{
    LetterView(symbol: "A")
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.green)
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "Q")
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.clear)
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "C")
    {
        EmptyView()
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()

    LetterView(symbol: nil)
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.green)
    }
    .padding()
    
    LetterView(symbol: "T")
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.yellow)
    }
    .background(in: Rectangle())
    .backgroundStyle(.pink)
    .padding()
    
    LetterView(symbol: "X")
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.red)
    }
    .background(in: Rectangle())
    .backgroundStyle(.cyan)
    .padding()
    
    LetterView(symbol: "XYZ")
    {
        Circle()
            .frame(
                  minWidth: 10
                , idealWidth: 20
                , maxWidth: 40
                , minHeight: 10
                , idealHeight: 20
                , maxHeight: 40
            )
            .foregroundColor(.red)
    }
    .background(in: Rectangle())
    .backgroundStyle(.cyan)
    .padding()
}
