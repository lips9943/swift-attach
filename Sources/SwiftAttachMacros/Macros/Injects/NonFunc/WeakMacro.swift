import SwiftSyntax
//
//  WeakMacro.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/3/26.
//
import SwiftSyntaxMacros

public struct WeakMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        return []
    }
}
