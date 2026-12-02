//
//  DoubleProtocolTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 11/28/26.
//
import SwiftAttach

protocol A {}
protocol B {}

class TestService: A, B {}

@Service
class DoubleProtocolImplements {
    @Named("DoubleClasses")
    private var test: (A & B)!
}

@AttachConfig
struct DoubleProtocolConfiguration {
    @Named("DoubleClasses")
    @Singleton
    func getDoubles() -> A & B { TestService() }
}
