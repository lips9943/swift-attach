//
//  NonImplementTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach

private struct NonImplementTest {}

@Service
//@DeinitResource
private class NonImplementTestService {
    @NonImplement
    @Singleton
    var testService: NonImplementTest?
}

@AttachConfig
private class NonImplementTestConfig {
    @NonImplement
    @Singleton
    func getOne() -> NonImplementTest { NonImplementTest() }
}

func nonImplementTest() {
    NonImplementTestConfig()
    
    let service = NonImplementTestService()
    if service.testService != nil {
        print("NonImplement Pass")
    } else {
        print("NonImplement Failed")
    }
}
