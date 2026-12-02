//
//  TestAttachConfig.swift
//  SwiftAttach
//
//  Created by 고혁준 on 12/2/26.
//
import SwiftAttach

@AttachConfig
class TestAttachConfig {
    func getTestActor() -> TestActorService { TestActorServiceImpl() }
    func getTestClass() -> any TestClassService { TestClassServiceImpl() }
    func getTestStruct() -> TestStructService { TestStructServiceImpl() }
}
