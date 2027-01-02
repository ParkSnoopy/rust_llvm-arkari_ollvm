; REQUIRES: x86-registered-target
; RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -O0 -llvm-verify-each \
; RUN:   -mllvm -irobf-cse -emit-llvm -o %t.O0.ll %s
; RUN: FileCheck %s --input-file=%t.O0.ll
; RUN: FileCheck %s --check-prefix=NO-PLAINTEXT --input-file=%t.O0.ll
; RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -O2 -llvm-verify-each \
; RUN:   -mllvm -irobf-cse -emit-llvm -o %t.O2.ll %s
; RUN: FileCheck %s --input-file=%t.O2.ll
; RUN: FileCheck %s --check-prefix=NO-PLAINTEXT --input-file=%t.O2.ll
; RUN: %clang_cc1 -triple x86_64-unknown-linux-gnu -emit-obj -o %t.o %t.O0.ll
;
; Keep the original threadlocal.address intrinsics: replacing their operands
; with non-TLS buffers violates their contract. Both the decoded bytes and
; the lazy-decryption guard must be per-thread, including UTF-16 and constant
; aggregate users. The encrypted pool itself remains shared.
;
; CHECK-DAG: @[[BYTE:dec[0-9]+tls8]] = private thread_local(localexec) global [4 x i8] zeroinitializer, align 32
; CHECK-DAG: @[[BYTE_STATUS:dec_status_[0-9]+tls8]] = private thread_local(localexec) global i32 0
; CHECK-DAG: @[[WIDE:dec[0-9]+tls16]] = private thread_local(initialexec) global [3 x i16] zeroinitializer, align 16
; CHECK-DAG: @[[WIDE_STATUS:dec_status_[0-9]+tls16]] = private thread_local(initialexec) global i32 0
; CHECK-DAG: @[[AS:dec[0-9]+as8]] = private thread_local(localdynamic) addrspace(1) global [4 x i8] zeroinitializer, align 8
; CHECK-DAG: @[[AS_STATUS:dec_status_[0-9]+as8]] = private thread_local(localdynamic) global i32 0
; CHECK-DAG: @dec_tls_view = private thread_local(initialexec) global { ptr, i64 } zeroinitializer, align 16
; CHECK-DAG: @dec_status_tls_view = private thread_local(initialexec) global i32 0
; CHECK-DAG: @EncryptedStringTable = private global
;
; Each accessor must still call the decoder, which tests the current thread's
; guard, before obtaining that thread's decoded address.
; CHECK-LABEL: define {{.*}}ptr @bytes()
; CHECK: call void @goron_decrypt_string_i8(ptr @[[BYTE]], {{.*}}ptr @[[BYTE_STATUS]])
; CHECK: call ptr @llvm.threadlocal.address.p0(ptr @[[BYTE]])
; CHECK-LABEL: define {{.*}}ptr @wide()
; CHECK: call void @goron_decrypt_string_i16(ptr @[[WIDE]], {{.*}}ptr @[[WIDE_STATUS]])
; CHECK: call ptr @llvm.threadlocal.address.p0(ptr @[[WIDE]])
; CHECK-LABEL: define {{.*}}ptr addrspace(1) @address_space()
; CHECK: [[AS_CAST:%[^ ]+]] = addrspacecast ptr addrspace(1) @[[AS]] to ptr
; CHECK: call void @goron_decrypt_string_i8(ptr [[AS_CAST]], {{.*}}ptr @[[AS_STATUS]])
; CHECK: call ptr addrspace(1) @llvm.threadlocal.address.p1(ptr addrspace(1) @[[AS]])
; CHECK-LABEL: define {{.*}}ptr @aggregate()
; CHECK: call void @__global_variable_initializer_tls_view(ptr @dec_tls_view)
; CHECK: call ptr @llvm.threadlocal.address.p0(ptr @dec_tls_view)
;
; NO-PLAINTEXT-NOT: c"TLS\00"
; NO-PLAINTEXT-NOT: [i16 84, i16 76, i16 0]
; NO-PLAINTEXT-NOT: c"AS!\00"
; NO-PLAINTEXT-NOT: c"shared\00"

target triple = "x86_64-unknown-linux-gnu"

@tls8 = private thread_local(localexec) constant [4 x i8] c"TLS\00", align 32
@tls16 = private thread_local(initialexec) constant [3 x i16] [i16 84, i16 76, i16 0], align 16
@as8 = private thread_local(localdynamic) addrspace(1) constant [4 x i8] c"AS!\00", align 8
@shared = private constant [7 x i8] c"shared\00", align 1
@tls_view = private thread_local(initialexec) constant { ptr, i64 } { ptr @shared, i64 7 }, align 16

declare ptr @llvm.threadlocal.address.p0(ptr)
declare ptr addrspace(1) @llvm.threadlocal.address.p1(ptr addrspace(1))

define ptr @bytes() noinline optnone {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @tls8)
  ret ptr %p
}

define ptr @wide() noinline optnone {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @tls16)
  ret ptr %p
}

define ptr addrspace(1) @address_space() noinline optnone {
  %p = call ptr addrspace(1) @llvm.threadlocal.address.p1(ptr addrspace(1) @as8)
  ret ptr addrspace(1) %p
}

define ptr @aggregate() noinline optnone {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @tls_view)
  ret ptr %p
}