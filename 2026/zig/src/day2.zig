const std = @import("std");

/// Clockwise ring: red, orange, yellow, green, blue, violet.
const seq = "roygbv";
const seqLen: u8 = seq.len;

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
    var list: [seqLen * seqLen]u8 = @splat(0);
    for (0..seqLen) |from| {
        for (0..seqLen) |to| {
            list[from * seqLen + to] = if (to > from) to - from else seqLen + to - from;
        }
    }
    break :br list;
};

fn calcDistance(from: u8, to: u8) u8 {
    return distMap[from * seqLen + to];
}

/// Counterclockwise from red: red, violet, blue, green, yellow, orange.
const visitOrder = br: {
    var list: [seqLen]u8 = undefined;
    for (0..seqLen) |i| {
        list[i] = @intCast((seqLen - i) % seqLen);
    }
    break :br list;
};

pub fn result1(input: []const u8) ?usize {
    var sum: usize = 0;
    var curPos: u8 = 0;
    for (input) |ch| {
        const chIndex = seqMap[ch];
        if (chIndex == notOnRing) return null;
        sum += calcDistance(curPos, chIndex);
        curPos = chIndex;
    }
    return sum;
}

pub fn result2(input: []const u8) ?usize {
    var counts: [seqLen]usize = @splat(0);
    for (input) |ch| {
        const chIndex = seqMap[ch];
        if (chIndex == notOnRing) return null;
        counts[chIndex] += 1;
    }

    var sum: usize = 0;
    var curPos: u8 = 0;
    for (visitOrder) |ringPos| {
        if (counts[ringPos] == 0) continue;
        sum += calcDistance(curPos, ringPos);
        sum += (counts[ringPos] - 1) * seqLen;
        curPos = ringPos;
    }
    return sum;
}

test "part 1 example" {
    try std.testing.expectEqual(16, result1("obbvb").?);
    try std.testing.expectEqual(11, result1("roygbv").?);
    try std.testing.expectEqual(30, result1("vbgyor").?);
    try std.testing.expectEqual(35, result1("vvvvvv").?);
}

test "part 2 example" {
    try std.testing.expectEqual(32, result2("rybryb").?);
    try std.testing.expectEqual(33, result2("vrvbvg").?);
    try std.testing.expectEqual(55, result2("groovyyoyo").?);
    try std.testing.expectEqual(103, result2("roygbvroygbvroygbv").?);
}
