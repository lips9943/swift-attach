//
//  SharedTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach
import Foundation

@Service
private class SharedTestService {
    @Singleton
    var testClass: (any TestClassService)?
}

@Service
private class SharedTestService2 {
    @Singleton
    var testClass: (any TestClassService)?
}

func sharedTest() {    
    let service = SharedTestService()
    let service2 = SharedTestService2()
    if let c1 = service.testClass,
       let c2 = service2.testClass,
       let uuid1 = c1.id as? UUID,
       let uuid2 = c2.id as? UUID,
       uuid1 == uuid2
    {
        print("Shared Scope Pass")
    } else {
        print("Shared Scope Failed")
    }
}
