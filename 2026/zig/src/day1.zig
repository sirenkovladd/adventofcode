const std = @import("std");

const counts_len = 1000;

fn indexOfWorstTopId(counts: *const [counts_len]u16, bestIds: []const usize) usize {
    var worstSlot: usize = 0;
    var worstCount: u16 = counts[bestIds[0]];
    var worstId: usize = bestIds[0];
    for (bestIds[1..], 1..) |id, slot| {
        const count = counts[id];
        if (count < worstCount or (count == worstCount and id > worstId)) {
            worstSlot = slot;
            worstCount = count;
            worstId = id;
        }
    }
    return worstSlot;
}

pub fn result1(allocator: std.mem.Allocator, input: []const u8) ?usize {
    _ = allocator;
    var counts: [counts_len]u16 = @splat(0);

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        const value = std.mem.trim(u8, token, "\r");
        if (value.len == 0) continue;
        const id = std.fmt.parseInt(u16, value, 10) catch return null;
        if (id >= counts.len) return null;
        counts[id] += 1;
    }

    var bestIds: [3]usize = .{ 0, 1, 2 };
    var worstSlot = indexOfWorstTopId(&counts, bestIds[0..]);

    for (counts[3..], 3..) |count, id| {
        const worstCount = counts[bestIds[worstSlot]];
        const worstId = bestIds[worstSlot];
        if (count > worstCount or (count == worstCount and id < worstId)) {
            bestIds[worstSlot] = id;
            worstSlot = indexOfWorstTopId(&counts, bestIds[0..]);
        }
    }

    return bestIds[0] * bestIds[1] * bestIds[2];
}

pub fn result2(allocator: std.mem.Allocator, input: []const u8) ?usize {
    _ = allocator;
    _ = input;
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

test "part 1 matches puzzle example" {
    try std.testing.expectEqual(@as(?usize, 186276), result1(std.testing.allocator, test_example));
}

test "part 1 handles trailing newline and CRLF" {
    const input = "57\r\n57\r\n55\r\n57\r\n76\r\n78\r\n57\r\n45\r\n43\r\n78\r\n43\r\n76\r\n43\r\n78\r\n57\r\n45\r\n57\r\n76\r\n43\r\n43\r\n76\r\n";
    try std.testing.expectEqual(@as(?usize, 186276), result1(std.testing.allocator, input));
}

test "part 1 rejects an out-of-range ID" {
    try std.testing.expectEqual(@as(?usize, null), result1(std.testing.allocator, "1000\n"));
}

test "part 1 rejects a non-numeric line" {
    try std.testing.expectEqual(@as(?usize, null), result1(std.testing.allocator, "oops\n"));
}

test "part 1 keeps ID 0 eligible without duplicating it" {
    const input = "0\n0\n1\n1\n2\n2\n3\n";
    try std.testing.expectEqual(@as(?usize, 0), result1(std.testing.allocator, input));
}

test "u16 counts survive 256 repeats" {
    var buffer: [256 * 2]u8 = undefined;
    for (0..256) |i| {
        buffer[i * 2] = '1';
        buffer[i * 2 + 1] = '\n';
    }
    try std.testing.expectEqual(@as(?usize, 0), result1(std.testing.allocator, &buffer));
}

test "part 2 is still TODO" {
    try std.testing.expectEqual(@as(?usize, null), result2(std.testing.allocator, ""));
}
