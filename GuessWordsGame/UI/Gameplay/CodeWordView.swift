//
//  CodeWordView.swift
//  GuessWordsGame
//
//  Created by dodd on 02.10.2026.
//

import SwiftUI

public typealias fCodewordLetterTapped = (Int) -> Void

public struct CodeWordView: View
{    
    // MARK: Data In
    public let codeWordData: CodeWord
    
    // MARK: Data Shared with Me
    @Binding
    private var selection: Int
    
    // MARK: Data Owned by Me
    @Namespace private var selectionNamespace
    
    private let letterTapped: fCodewordLetterTapped
    
    public init(
          codeWordData: CodeWord
        , selection   : Binding<Int> = .constant(-1)
        , letterTapped: @escaping fCodewordLetterTapped = { _ in }
    )
    {
        self.codeWordData = codeWordData
        self._selection   = selection
        self.letterTapped = letterTapped
    }
    
    // MARK: - body
    public var body: some View
    {
        HStack
        {
            ForEach(codeWordData.letterDigits.indices, id: \.self)
            {
                letterIndex in
                
                Button(
                      action:
                    {
                        letterTapped(letterIndex)
                    }
                    , label:
                    {
                        if codeWordData.isMasterCode && codeWordData.isHidden
                        {
                            RoundedRectangle(cornerRadius: 10)
                                .aspectRatio(1, contentMode: .fit )
                                .foregroundStyle(.gray)
                                .transaction { $0.animation = nil }
                        }
                        else
                        {
                            LetterView(
                                  symbol: codeWordData.letterDigits[letterIndex]
                                , indicatorView:
                                {
                                    indicatorView(at: letterIndex)
                                }
                            )
                            .background
                            { // selection background
                                Group
                                {
                                    if selection == letterIndex, codeWordData.kind == .guess
                                    {
                                        Selection.shape
                                            .foregroundStyle(Selection.color)
                                            .matchedGeometryEffect(id: "selection", in: selectionNamespace)
                                    }
                                }
                                .animation(.selection, value: selection)
                                
                            } // LetterView
                        } // else
                    } // Button.label
                ) // Button
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 80, maxHeight: 80)
                .disabled(self.codeWordData.kind != .guess)
                
            } // ForEach
        } // HStack
    } // body
    
    
    @ViewBuilder
    private func indicatorView(at index: Int) -> some View
    {
        switch codeWordData.kind
        {
        case .attempt(let matches):
            let indicatorColor = indicatorColor(at: index, in: matches)
            indicatorShape.foregroundColor(indicatorColor)
            
        default:
            EmptyView();
        }
    }
    
    private func indicatorColor(
          at index  : Int
        , in matches: Array<Match>
    ) -> Color
    {
        guard index >= 0
            , index < matches.count
        else
        {
            return Color.clear
        }
        
        switch matches[index]
        {
        case .nomatch:
            return .red
        case .inexact:
            return .yellow
        case .exact:
            return .green
        } // switch
    }
    
    private let indicatorShape: some View =
        Circle()
            .frame(
                  width : 15
                , height: 15
            )
            .padding(.bottom, 5)
} //CodeWordView


fileprivate struct Selection
{
    static let border      : CGFloat = 5
    static let cornerRadius: CGFloat = 10
    static let color       : Color   = Color.gray(0.85)
    static let shape = RoundedRectangle(cornerRadius: cornerRadius)
}

#Preview(traits: .swiftData)
{
    @Previewable @State var tmpDataActorBackground: CodeWordEditActor?
    @Previewable @State var tmpDataActorMain: CodeWordEditActor?
    
    Group
    {
        if let tmpDataActorBackground, let tmpDataActorMain
        {
            CodeWordView(
                codeWordData: CodeWord(
                    word: "UNK"
                    , kind: .unknown
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "YES"
                    , kind: .master(isHidden: true)
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "HOME"
                    , kind: .guess
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "DOOR" // actually "BOOK"
                    , kind: .attempt(matches: [.nomatch, .exact, .exact, .nomatch])
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "BILL" // actually "LIME"
                    , kind: .attempt(matches: [.nomatch, .exact, .inexact, .inexact])
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "AKKORD"
                    , kind: .attempt(matches: [.nomatch, .inexact, .inexact, .exact, .nomatch, .nomatch])
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "DOG"
                    , kind: .attempt(matches: [.inexact, .exact, .inexact])
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
            
            CodeWordView(
                codeWordData: CodeWord(
                    word: "G P" // "GAP" with an  actual gap; actually "RAP"
                    , kind: .attempt(matches: [.inexact, .nomatch, .exact])
                    , dataActorBackground: tmpDataActorBackground
                    , dataActorMain: tmpDataActorMain
                )
            )
            .padding(.horizontal)
        }
    }
    .task
    {
        tmpDataActorBackground = await DataActorFactory.shared.getDataActorBuilder()()
        tmpDataActorMain = await DataActorFactory.shared.getDataActorBuilderWithMainContext()()
    }
    
} // preview
