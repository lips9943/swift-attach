//
//  TestClass.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import Foundation

protocol TestClassService: Identifiable, Equatable {
    var count: Int { get }
    func add()
}

class TestClassServiceImpl: TestClassService {
    let id: UUID
    var count: Int = 0
    
    init() {
        self.id = UUID()
    }
    
    func add() {
        count += 1
    }
    
    static func == (lhs: borrowing TestClassServiceImpl, rhs: borrowing TestClassServiceImpl) -> Bool {
        lhs.id == rhs.id
    }
}
