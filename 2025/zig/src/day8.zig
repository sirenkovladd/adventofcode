const std = @import("std");

pub fn result1(input: []const u8) ?usize {
    _ = input;
    return null;
}

// pub fn result2(allocator: std.mem.Allocator, input: []const u8) !usize {
//     return null;
// }
