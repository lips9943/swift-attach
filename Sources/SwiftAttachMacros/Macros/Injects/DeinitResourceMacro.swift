//
//  DeinitResourceMacro.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/3/26.
//
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftOperators
import Foundation

public struct DeinitResourceMacro {
    
}

extension DeinitResourceMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let objects = SyntaxUtil.objectType(from: declaration) else { return [] }
        
        var onlyShared: String = "false"
        if let targetAttr = objects.attributes.first(where: { $0.name == "DeinitResource" }),
           let param = targetAttr.arguments.first(where: { $0.name == "onlyShared" }),
           param.value == "true"
        {
            onlyShared = "true"
        }
        
        let members = SyntaxUtil.findMemberSyntaxsByBlock(from: declaration.memberBlock)
        let parameters: String = members
            .compactMap { member in
                guard !member.attributes.contains(where: {$0.name == "Ignore"}) else { return nil }
                guard member.attributes.contains(where: { $0.name == "Singleton"}) &&
                      (member.type.contains("Service") ||
                       member.type.contains("Repository") ||
                       member.type.contains("UseCase") ||
                       member.type.contains("Usecase") ||
                       member.type.contains("Util") ||
                       member.type.contains("ViewModel") ||
                       member.type.contains("Context") ||
                       member.type.contains("DataSource") ||
                       member.attributes.contains(where: { $0.name == "NonImplement" }))
                else { return nil }
                
                if member.attributes.contains(where: { $0.name == "NonImplement" }) {
                    return "container.unregister(type: \(member.type).self, protocol: nil, onlyShared: \(onlyShared))"
                } else if member.attributes.contains(where: { $0.name == "Named" }),
                          let firstValue = member.attributes.first,
                          let parameterValue = firstValue.arguments.first?.value
                {
                    return "container.unregister(customKey: \(parameterValue), protocol: \(member.type).self, onlyShared: \(onlyShared))"
                } else {
                    return "container.unregister(customKey: \"\(SyntaxUtil.eraseExpr(from: member.type))Impl\", protocol: \(member.type).self, onlyShared: \(onlyShared))"
                }
            }.joined(separator: "\n")
        
        return [
            """
            deinit {
                let container = SwiftAttach.Container()
                \(raw: parameters)
            }
            """
        ]
    }
}
