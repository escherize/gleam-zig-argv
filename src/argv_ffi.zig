// Zig FFI for argv on the Gleam zig target.
const std = @import("std");
const P = @import("../prelude.zig");
const Value = P.Value;

/// Returns #(runtime, program, arguments). The zig target compiles to a
/// standalone binary, so the runtime and the program are the same path.
pub fn load() Value {
    var iterator = std.process.Args.Iterator.init(P.process_args);
    var values: std.ArrayList(Value) = .empty;
    defer values.deinit(P.allocator);
    var program: Value = P.copyString("");
    var first = true;
    while (iterator.next()) |argument| {
        if (first) {
            P.drop(program);
            program = P.copyString(argument);
            first = false;
        } else {
            values.append(P.allocator, P.copyString(argument)) catch @panic("out of memory");
        }
    }
    const arguments = P.listFromSlice(values.items, P.emptyList());
    return P.tupleValue(&[_]Value{ P.dup(program), program, arguments });
}
