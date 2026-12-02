//
//  TransientTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach
import Foundation

@Service
private class TransientTestService {
    var testClass: (any TestClassService)?
}

func transientTest() {
    let service = TransientTestService()
    let service2 = TransientTestService()
    if let uuid1 = service.testClass?.id as? UUID,
       let uuid2 = service2.testClass?.id as? UUID,
       uuid1 != uuid2
    {
        print("Transient Scope Pass")
    } else {
        print("Transient Scope Failed")
    }
}
