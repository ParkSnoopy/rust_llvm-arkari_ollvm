; RUN: split-file %s %t
; RUN: opt -passes='default<O0>' -irobf-dummy -level-dummy=0 -verify-each -S %t/32.ll | FileCheck %s --check-prefix=PTR32
; RUN: opt -passes='default<O0>' -irobf-dummy -level-dummy=1 -verify-each -S %t/32.ll | FileCheck %s --check-prefix=PTR32
; RUN: opt -passes='default<O2>' -irobf-dummy -level-dummy=2 -verify-each -S %t/32.ll | FileCheck %s --check-prefix=PTR32
; RUN: opt -passes='default<O2>' -irobf-dummy -level-dummy=3 -verify-each -S %t/32.ll | FileCheck %s --check-prefix=PTR32
; RUN: opt -passes='default<O0>' -irobf-dummy -verify-each -S %t/swifterror.ll | FileCheck %s --check-prefix=SWIFT

; PTR32-LABEL: define i32 @dummy32(
; PTR32: load volatile i32
; PTR32: br i1 %dummy.route

; SWIFT-LABEL: define void @swift_error_only(ptr swifterror %error)
; SWIFT: load volatile i64
; SWIFT-NOT: ptrtoint ptr %error
; SWIFT: br i1 %dummy.route
; SWIFT-NOT: ptrtoint ptr %error
; SWIFT: ret void
; SWIFT-LABEL: define i32 @swift_error_then_integer(ptr swifterror %error, i32 %n)
; SWIFT: zext i32 %n{{[^ ]*}} to i64
; SWIFT-NOT: ptrtoint ptr %error
; SWIFT: br i1 %dummy.route
; SWIFT-LABEL: define void @swift_error_then_pointer(ptr swifterror %error, ptr %data)
; SWIFT: ptrtoint ptr %data{{[^ ]*}} to i64
; SWIFT-NOT: ptrtoint ptr %error
; SWIFT: br i1 %dummy.route

;--- 32.ll
target datalayout = "e-p:32:32-i64:64-n8:16:32-S128"

define i32 @dummy32(i32 %n) {
entry:
  %value = add i32 %n, 1
  ret i32 %value
}

;--- swifterror.ll
target datalayout = "e-p:64:64-i64:64-n8:16:32:64-S128"

define void @swift_error_only(ptr swifterror %error) {
entry:
  ret void
}

define i32 @swift_error_then_integer(ptr swifterror %error, i32 %n) {
entry:
  ret i32 %n
}

define void @swift_error_then_pointer(ptr swifterror %error, ptr %data) {
entry:
  ret void
}