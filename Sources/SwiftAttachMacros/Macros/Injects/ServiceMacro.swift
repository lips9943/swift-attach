//
//  ServiceMacro.swift
//  SwiftAttach
//
//  Created by Jun on 5/3/26.
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftOperators
import Foundation

public struct ServiceMacro {
    
}

extension ServiceMacro: MemberMacro {
    public static func expansion(
        of node: SwiftSyntax.AttributeSyntax,
        providingMembersOf declaration: some SwiftSyntax.DeclGroupSyntax,
        conformingTo protocols: [SwiftSyntax.TypeSyntax],
        in context: some SwiftSyntaxMacros.MacroExpansionContext
    ) throws -> [SwiftSyntax.DeclSyntax] {
        guard let objects = SyntaxUtil.objectType(from: declaration) else { return [] }
        
        var variable: String
        switch objects.type {
        case .class:
            variable = "var"
        case .struct, .actor:
            variable = "var"
        case .protocol, .enum:
            CompileErrorHandler.e(declaration, context, message: "do not support the Object")
            return []
        }
        let members = SyntaxUtil.findMemberSyntaxsByBlock(from: declaration.memberBlock)
        
        // init 안에 들어갈 파라미터를 계산
        let parameters: [DeclSyntax] = members
            .compactMap { member in
                guard !member.attributes.contains(where: {$0.name == "Ignore"}) else { return nil }
                guard member.attributes.contains(where: { $0.name == "Named"}) ||
                        (member.type.contains("Service") ||
                         member.type.contains("Repository") ||
                         member.type.contains("UseCase") ||
                         member.type.contains("Usecase") ||
                         member.type.contains("Util") ||
                         member.type.contains("ViewModel") ||
                         member.type.contains("Context") ||
                         member.type.contains("DataSource")) ||
                         member.attributes.contains(where: { $0.name == "NonImplement" })
                else { return nil }
                var scope = member.attributes.contains(where: { $0.name == "Singleton" }) ? ".shared" : ".transient"
                scope = member.attributes.contains(where: { $0.name == "Weak" }) ? ".weak" : scope
                if member.attributes.contains(where: { $0.name == "NonImplement" }) {
                    return "private \(raw: variable) _\(raw: member.name): \(raw: member.type)? {Container().resolveOptional(\(raw: member.type).self, scope: \(raw: scope))}"
                } else if member.attributes.contains(where: { $0.name == "Named" }),
                          let firstValue = member.attributes.first,
                          let parameterValue = firstValue.arguments.first?.value {
                    return "private \(raw: variable) _\(raw: member.name): \(raw: member.type)? { Container().resolve(impl: \(raw: parameterValue), protocol: \(raw: member.type).self, scope: \(raw: scope)) }"
                } else {
                    return "private \(raw: variable) _\(raw: member.name): \(raw: member.type)? { Container().resolve(impl: \"\(raw: SyntaxUtil.eraseExpr(from: member.type))Impl\", protocol: \(raw: member.type).self, scope: \(raw: scope)) }"
                }
            }
        
        // 초기화에 들어갈 값이 없다면 []를 반환.
        guard !parameters.isEmpty else { return [] }
        
        return parameters
    }
}

extension ServiceMacro: MemberAttributeMacro {
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingAttributesFor member: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AttributeSyntax] {
        // 변수 선언만 처리
        
        guard let variable = member.as(VariableDeclSyntax.self),
              let type = variable.bindings.first?.typeAnnotation?.type.trimmedDescription else { return [] }
        
        for attribute in variable.attributes {
            guard let att = attribute.as(AttributeSyntax.self),
                  att.attributeName.trimmedDescription != "Ignore" else { return [] }
            
            if att.attributeName.trimmedDescription == "Named" ||
               att.attributeName.trimmedDescription == "NonImplement" ||
               att.attributeName.trimmedDescription == "Singleton" {
                return [ AttributeSyntax("@PropertyInjection") ]
            }
        }
        
        if type.contains("Service") ||
           type.contains("Repository") ||
           type.contains("UseCase") ||
           type.contains("Usecase") ||
           type.contains("Util") ||
           type.contains("ViewModel") ||
           type.contains("DataSource") ||
           type.contains("Context")
        {
            return [ AttributeSyntax("@PropertyInjection") ]
        }
        
        return []
    }
    
    
}


//extension ServiceMacro: ExtensionMacro {
//    public static func expansion(
//        of node: SwiftSyntax.AttributeSyntax,
//        attachedTo declaration: some SwiftSyntax.DeclGroupSyntax,
//        providingExtensionsOf type: some SwiftSyntax.TypeSyntaxProtocol,
//        conformingTo protocols: [SwiftSyntax.TypeSyntax],
//        in context: some SwiftSyntaxMacros.MacroExpansionContext
//    ) throws -> [SwiftSyntax.ExtensionDeclSyntax] {
//        guard let objectType = SyntaxUtil.objectType(from: declaration) else { return [] }
//        let members = SyntaxUtil.collectStoredProperties(from: declaration.memberBlock)
//
//
//
//        return [
//            try .init(
//            """
//            extension \(raw: objectType.name): _RegisterContainer {
//                public static func _register(into container: Container) {
//
//                }
//            }
//            """
//            )
//        ]
//    }
//}

//extension ServiceMacro: PeerMacro {
//    public static func expansion(
//        of node: SwiftSyntax.AttributeSyntax,
//        providingPeersOf declaration: some SwiftSyntax.DeclSyntaxProtocol,
//        in context: some SwiftSyntaxMacros.MacroExpansionContext
//    ) throws -> [SwiftSyntax.DeclSyntax] {
//        guard let objectType = SyntaxUtil.objectType(from: declaration),
//              let protocols = objectType.inheritType?.filter({ $0.contains("Service") }) else { return [] }
//
//        if protocols.isEmpty {
//            CompileErrorHandler.e(declaration, context, message: { "Protocol name must be suffix as 'Service' and can not found: \(protocols)" })
//        }
//
//        let factoryName = firstProtocol.map { "\($0)_Factory_Attach" } ?? "\(name)_Factory_Attach"
//        let returnType = firstProtocol ?? name
//
//        return [
//            """
//            public struct \(raw: factoryName) {
//                public static func instance() -> \(raw: returnType) {
//                    let i = \(raw: name)()
//                    return i
//                }
//            }
//            """
//        ]
//    }
//}
