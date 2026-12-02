//
//  TestDeinitResource.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/3/26.
//
import SwiftAttach
import Foundation

private struct NonImplementTest {}

@Service
@DeinitResource
private class TestDeinitResourceService {
    @Singleton
    var testService: (any TestClassService)?
}

func deinitResourceTest() {
    var service: TestDeinitResourceService? = TestDeinitResourceService()
    
    if service?.testService != nil {
        service = nil
        let service2 = TestDeinitResourceService()
        if service2.testService == nil {
            print("Deinit Resource Pass")
            return
        }
    }
    
    print("Deinit Resource Failed")
}
