//
//  TestStruct.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//

protocol TestStructService {
    var count: Int { get }
    mutating func add()
}

struct TestStructServiceImpl: TestStructService {
    var count: Int = 0
    
    mutating func add() {
        count += 1
    }
}
