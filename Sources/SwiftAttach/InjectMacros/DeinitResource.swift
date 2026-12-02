//
//  DeinitResource.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/3/26.
//

@attached(member, names: arbitrary)
public macro DeinitResource() = #externalMacro(module: "SwiftAttachMacros", type: "DeinitResourceMacro")

@attached(member, names: arbitrary)
public macro DeinitResource(onlyShared: Bool) = #externalMacro(module: "SwiftAttachMacros", type: "DeinitResourceMacro")
