//
//  RandomNameNonImplementTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach

class RandomNameNonImplementTest {}

@Service
class RandomNameNonImplementTestService {
    @NonImplement
    var testclass: RandomNameNonImplementTest!
}


@AttachConfig
class RandomNameNonImplementTestConfig {
    @NonImplement
    func getRandomNameNonImplementTest() -> RandomNameNonImplementTest { RandomNameNonImplementTest() }
}
