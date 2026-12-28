// RUN: mlir-opt -convert-func-to-llvm %s | FileCheck %s

// CHECK-LABEL: func @check_attributes
// CHECK-SAME: {dialect.a = true, dialect.b = 4 : i64}
func.func @check_attributes(%int: i64 {dialect.a = true, dialect.b = 4 : i64 }) {
  return
}

// CHECK-LABEL: func @check_memref
// When expanding the memref to multiple arguments, argument attributes should be dropped entirely.
// CHECK-NOT: {llvm.noalias}
func.func @check_memref(%static: memref<10x20xf32> {llvm.noalias}) {
  return
}

// CHECK-LABEL: func @check_multiple
// CHECK-SAME: %{{.*}}: f32 {first.arg = true}, %{{.*}}: i64 {second.arg = 42 : i32}
func.func @check_multiple(%first: f32 {first.arg = true}, %second: i64 {second.arg = 42 : i32}) {
  return
}

// CHECK-LABEL: llvm.func @captures(
// CHECK-SAME: !llvm.ptr {llvm.captures = #llvm.captures<none>, llvm.readonly}
// CHECK-LABEL: llvm.func @_mlir_ciface_captures(
// CHECK-SAME: !llvm.ptr {llvm.captures = #llvm.captures<none>, llvm.readonly}
func.func @captures(%ptr: !llvm.ptr {llvm.captures = #llvm.captures<none>, llvm.readonly}) attributes {llvm.emit_c_interface} {
  return
}

// CHECK-LABEL: llvm.func @legacy_nocapture(
// CHECK-SAME: !llvm.ptr {llvm.nocapture, llvm.readonly}
// CHECK-LABEL: llvm.func @_mlir_ciface_legacy_nocapture(
// CHECK-SAME: !llvm.ptr {llvm.nocapture, llvm.readonly}
func.func @legacy_nocapture(%ptr: !llvm.ptr {llvm.nocapture, llvm.readonly}) attributes {llvm.emit_c_interface} {
  return
}


// Signed integers should get llvm.signext on arguments and results.
// CHECK-LABEL: llvm.func @signed_integer_arg_res
// CHECK-SAME: (%{{.*}}: i32 {llvm.signext}) -> (i32 {llvm.signext})
func.func @signed_integer_arg_res(%x: si32) -> si32 {
  return %x : si32
}

// Unsigned integers should get llvm.zeroext on arguments and results.
// CHECK-LABEL: llvm.func @unsigned_integer_arg_res
// CHECK-SAME: (%{{.*}}: i32 {llvm.zeroext}) -> (i32 {llvm.zeroext})
func.func @unsigned_integer_arg_res(%x: ui32) -> ui32 {
  return %x : ui32
}

// Explicit extension attributes should be kept.
// CHECK-LABEL: llvm.func @explicit_signext
// CHECK-SAME: (%{{.*}}: i32 {llvm.signext}) -> (i32 {llvm.signext})
func.func @explicit_signext(%x: i32 {llvm.signext}) -> (i32 {llvm.signext}) {
  return %x : i32
}

// CHECK-LABEL: llvm.func @explicit_zeroext
// CHECK-SAME: (%{{.*}}: i32 {llvm.zeroext}) -> (i32 {llvm.zeroext})
func.func @explicit_zeroext(%x: i32 {llvm.zeroext}) -> (i32 {llvm.zeroext}) {
  return %x : i32
}

// llvm.noext should not be replaced with llvm.signext.
// CHECK-LABEL: llvm.func @explicit_noext
// CHECK-SAME: (%{{.*}}: i32 {llvm.noext}) -> (i32 {llvm.noext})
func.func @explicit_noext(%x: si32 {llvm.noext}) -> (si32 {llvm.noext}) {
  return %x : si32
}

// Signless integers should not get an extension attribute.
// CHECK-LABEL: llvm.func @signless_no_extension
// CHECK-SAME: (%{{.*}}: i32) -> i32
func.func @signless_no_extension(%x: i32) -> i32 {
  return %x : i32
}

// An argument that becomes several LLVM arguments should not get attributes
// on the new parts. The signed result should still get llvm.signext.
// CHECK-LABEL: llvm.func @expanded_memref_arg
// CHECK-SAME: !llvm.ptr, !llvm.ptr, i64, i64, i64) -> (i32 {llvm.signext})
func.func private @expanded_memref_arg(%m: memref<4xf32> {llvm.noalias}) -> si32
