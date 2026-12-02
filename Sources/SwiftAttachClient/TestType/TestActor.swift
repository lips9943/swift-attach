//
//  TestActor.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
protocol TestActorService: Sendable {
//    var count: Int { get }
}

actor TestActorServiceImpl: TestActorService {
    var count: Int
    init(count: Int) {
        self.count = count
    }
}
