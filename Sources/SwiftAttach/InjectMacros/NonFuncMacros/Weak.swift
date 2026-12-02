//
//  Weak.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/3/26.
//

@attached(peer)
public macro Weak() = #externalMacro(module: "SwiftAttachMacros", type: "WeakMacro")
