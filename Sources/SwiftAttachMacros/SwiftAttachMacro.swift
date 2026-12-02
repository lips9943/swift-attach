import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftDiagnostics
import Foundation


@main
struct SwiftAttachPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ServiceMacro.self,
        PropertyInjectionMacro.self,
        AttachConfigMacro.self,
        DeinitResourceMacro.self,
        
        // Non Functional Macros
        IgnoreMacro.self,
        NonImplementMacro.self,
        SingletonMacro.self,
        NamedMacro.self,
        WeakMacro.self
    ]
}


struct CompileErrorHandler {
    static func e(_ decl: some SyntaxProtocol, _ context: some MacroExpansionContext, message: @autoclosure () -> String) {
        context.diagnose(
            Diagnostic(node: decl, message: MacroExpansionErrorMessage(message()))
        )
    }
}

