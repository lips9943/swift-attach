//
//  TestClass.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//

protocol TestClassService {
    var count: Int { get }
    func add()
}

class TestClassServiceImpl: TestClassService {
    var count: Int = 0
    
    func add() {
        count += 1
    }
}
