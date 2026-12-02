//
//  WeakTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach
import Foundation

@Service
@DeinitResource(onlyShared: true)
private class SharedTestService {
    @Singleton
    var testClass: (any TestClassService)?
}

@Service
private class WeakTestService {
    @Weak
    var testClass: (any TestClassService)?
}

func weakTest() {
    var sharedService: SharedTestService? = SharedTestService()
    let weakService = WeakTestService()
    let weakService2 = WeakTestService()
    
    if let uuid1 = sharedService?.testClass?.id as? UUID,
       let uuid2 = weakService.testClass?.id as? UUID,
       let uuid3 = weakService2.testClass?.id as? UUID,
       uuid1 == uuid2, uuid2 == uuid3
    {
        sharedService = nil
        sharedService = SharedTestService()
        let weakService3 = WeakTestService()
        
        if let uuid4 = sharedService?.testClass?.id as? UUID,
           let uuid5 = weakService3.testClass?.id as? UUID,
           uuid4 != uuid1, uuid4 == uuid5
        {
            print("Weak Scope Pass")
            return
        }
    }
    
    print("Weak Scope Failed")
}

