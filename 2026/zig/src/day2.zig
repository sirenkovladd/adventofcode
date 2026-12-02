const std = @import("std");

const seq = "roygbv";
const biggestChar = br: {
    var max = seq[0];
    for (seq[1..]) |ch| {
        if (ch > max) {
            max = ch;
        }
    }
    break :br max;
};
const seqMap = br: {
    var list: [std.math.maxInt(u8)]u8 = @splat(0);
    for (0.., seq) |i, ch| {
        list[ch] = @intCast(i);
    }
    break :br list;
};
const distMap = br: {
    var list: [seq.len * seq.len]u16 = @splat(0);
    for (0..seq.len) |from| {
        for (0..seq.len) |to| {
            const index = from * seq.len + to;
            if (to > from) {
                list[index] = to - from;
            } else {
                list[index] = seq.len + to - from;
            }
        }
    }
    break :br list;
};

fn calcDistance(findNext: u8, current: u8) u16 {
    return distMap[seqMap[current] * seq.len + seqMap[findNext]];
}

pub fn result1(input: []const u8) ?usize {
    var sum: u16 = 0;
    var curPos: u8 = 'r';
    for (input) |ch| {
        const distance = calcDistance(ch, curPos);
        sum += distance;
        // std.debug.print("ch: {c} -> {c}, sum: {} (+{})\n", .{ curPos, ch, sum, distance });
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
