; RUN: opt -passes='default<O0>' -irobf-fla -verify-each -S %s | FileCheck %s
; RUN: opt -passes='default<O2>' -irobf-fla -verify-each -S %s | FileCheck %s

; CHECK-LABEL: define {{.*}}i32 @branch(
; CHECK: switchVar = alloca
; CHECK: store volatile
; CHECK: switch i64

target datalayout = "e-p:64:64-i64:64-n8:16:32:64-S128"

define i32 @branch(i32 %value) noinline optnone {
entry:
  %positive = icmp sgt i32 %value, 0
  br i1 %positive, label %yes, label %no

yes:
  %increment = add i32 %value, 1
  ret i32 %increment

no:
  ret i32 0
}