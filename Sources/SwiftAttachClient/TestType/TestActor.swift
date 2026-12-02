//
//  TestActor.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
protocol TestActorService: Sendable {
    func getCount() async -> Int
    func add() async
}

actor TestActorServiceImpl: TestActorService {
    var count: Int = 0
    
    func getCount() async -> Int {
        count
    }
    
    func add() async {
        self.count += 1
    }
}
