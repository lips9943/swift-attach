//
//  UsecaseTest.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach

class TestUseCase {}

@Service
class TestUsecaseService {
    @NonImplement
    var usecase: TestUseCase!
}
