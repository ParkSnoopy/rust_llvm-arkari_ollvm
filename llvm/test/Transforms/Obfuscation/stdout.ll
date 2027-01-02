; RUN: opt -passes='default<O0>' -S %s -o - | opt -passes=verify -disable-output
; RUN: opt -passes='default<O2>' -S %s -o - | opt -passes=verify -disable-output
; RUN: opt -passes='default<O0>' -irobf-dummy -S %s -o - | opt -passes=verify -disable-output
; RUN: opt -passes='default<O0>' -S %s -o %t 2> %t.log
; RUN: FileCheck %s --check-prefix=LOG --input-file=%t.log
; LOG: stdout.ll

define i32 @identity(i32 %value) {
  ret i32 %value
}