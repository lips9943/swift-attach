//
//  AnyTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 11/27/26.
//

import SwiftAttach

protocol AnyTestParentProtocolService {
    associatedtype T
    func a<T>(p: T) -> T
}

extension AnyTestParentProtocolService {
    func a<T>(p: T) -> T {
        return p
    }
}

protocol AnyTestChildProtocolService: AnyTestParentProtocolService {}

final class AnyTestChildProtocolServiceImpl: AnyTestChildProtocolService {
    typealias T = String
    
    init() {}
}


// any가 파라미터에 포함되는 지 확인하고 에러가 없는 지 확인
@Service
final class AnyTest {
    private var testClass: (any AnyTestChildProtocolService)!
}

@AttachConfig
struct AnyTestAttachConfig {
    func getAnyTestClass() -> any AnyTestChildProtocolService { AnyTestChildProtocolServiceImpl() }
}
