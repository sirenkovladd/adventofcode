const std = @import("std");

/// Clockwise ring: red, orange, yellow, green, blue, violet.
const seq = "roygbv";

/// Anything not on the ring maps here instead of silently becoming 'r'.
const notOnRing = std.math.maxInt(u8);

/// Ring position of each byte; `notOnRing` for everything else.
const seqMap = br: {
    var list: [std.math.maxInt(u8) + 1]u8 = @splat(notOnRing);
    for (0.., seq) |i, ch| {
        list[ch] = @intCast(i);
    }
    break :br list;
};

/// Clockwise steps from one ring position to another; landing on the same
/// colour still costs a full lap.
const distMap = br: {
    var list: [seq.len * seq.len]u8 = @splat(0);
    for (0..seq.len) |from| {
        for (0..seq.len) |to| {
            list[from * seq.len + to] = if (to > from) to - from else seq.len + to - from;
        }
    }
    break :br list;
};

fn calcDistance(from: u8, to: u8) u8 {
    return distMap[seqMap[from] * seq.len + seqMap[to]];
}

pub fn result1(input: []const u8) ?usize {
    var sum: usize = 0;
    var curPos: u8 = seq[0];
    for (input) |ch| {
        if (seqMap[ch] == notOnRing) return null;
        sum += calcDistance(curPos, ch);
        curPos = ch;
    }
    return sum;
}

pub fn result2(input: []const u8) ?usize {
    _ = input;
    return null;
}

test "part 1 example" {
    try std.testing.expectEqual(16, result1("obbvb").?);
    try std.testing.expectEqual(11, result1("roygbv").?);
    try std.testing.expectEqual(30, result1("vbgyor").?);
    try std.testing.expectEqual(35, result1("vvvvvv").?);
}

test "a byte off the ring is rejected" {
    try std.testing.expectEqual(@as(?usize, null), result1("rov\n"));
}
