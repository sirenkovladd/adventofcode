// Advent of Code 2026 — Day 1 (Zig)
// Replace both result functions with your solution. input is the full
// contents of ../assert/day1.txt (gitignored personal input), embedded at compile time.
// Return null while a part is unimplemented; main.zig prints TODO.

pub fn result1(input: []const u8) ?usize {
    var lines: usize = 0;
    for (input) |c| {
        if (c == '\n') lines += 1;
    }
    if (input.len > 0 and input[input.len - 1] != '\n') lines += 1;
    return lines;
}

pub fn result2(input: []const u8) ?usize {
    _ = input;
    return null;
}

test "result1 counts lines" {
    try @import("std").testing.expectEqual(@as(?usize, 3), result1("alpha\nbeta\ngamma\n"));
}

test "result2 is TODO" {
    try @import("std").testing.expectEqual(@as(?usize, null), result2(""));
}
