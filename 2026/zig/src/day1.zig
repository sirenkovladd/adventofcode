// Advent of Code 2026 — Day 1 (Zig)

fn findLowest(table: [1000]u8, listIndex: []usize) usize {
    var low: usize = 0;
    var lowN: u8 = table[listIndex[low]];
    for (1.., listIndex[1..]) |i, n| {
        if (table[n] < lowN) {
            low = i;
            lowN = table[n];
        }
    }
    return low;
}

pub fn result1(allocator: std.mem.Allocator, input: []const u8) ?usize {
    var table: [1000]u8 = @splat(0);
    _ = allocator;
    var iter = std.mem.splitScalar(u8, input, '\n');
    while (iter.next()) |line| {
        const n = std.fmt.parseInt(u16, line, 10) catch unreachable;
        table[n] += 1;
    }
    var maxIndex: [3]usize = @splat(0);
    var lowest: usize = 0;
    for (1.., table[1..]) |i, n| {
        if (n > table[maxIndex[lowest]]) {
            maxIndex[lowest] = i;
            lowest = findLowest(table, maxIndex[0..]);
        }
    }
    return maxIndex[0] * maxIndex[1] * maxIndex[2];
}

pub fn result2(allocator: std.mem.Allocator, input: []const u8) ?usize {
    _ = input;
    _ = allocator;
    return null;
}

const test_example =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "example test 1" {
    const expect = std.testing.expectEqual;

    const res = result1(std.testing.allocator, test_example);
    try expect(186276, res);
}

const std = @import("std");
