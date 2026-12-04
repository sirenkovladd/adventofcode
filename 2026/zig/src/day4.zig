const std = @import("std");

const colors = "roygbv";
const Ripped = '?';

fn probe(input: []const u8, buf: []u8) bool {
    var i: usize = 0;
    for (input) |c| {
        // std.debug.print("buf={s} c={c} i={}\n", .{ buf, c, i });
        if (buf[i] == Ripped) {
            buf[i] = c;
        } else if (buf[i] != c and c != Ripped) {
            return false;
        }
        i = (i + 1) % buf.len;
    }
    return true;
}

fn calcRow(input: []const u8) usize {
    var buf: [100]u8 = undefined;
    for (1..input.len) |len| {
        @memcpy(buf[0..len], input[0..len]);
        // std.debug.print("input={s} ({}) buf={s}\n", .{ input, len, buf });
        if (probe(input, buf[0..len])) {
            return len;
        }
    }
    return input.len;
}

pub fn result1(input: []const u8) usize {
    var sum: usize = 0;

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        sum += calcRow(token);
    }

    return sum;
}

// pub fn result2(input: []const u8) ?usize {
//     _ = input;
//     return null;
// }

test "part 1 example" {
    // The six barcodes from the puzzle; their minimums add up to 16
    // (3 + 2 + 5 + 4 + 1 + 1).
    try std.testing.expectEqual(@as(?usize, 16), result1(
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ));
}

test "part 1 per barcode" {
    // Each barcode's own minimum, taken from the puzzle's walkthrough.
    try std.testing.expectEqual(@as(?usize, 3), result1("rgbrgbrgbr"));
    try std.testing.expectEqual(@as(?usize, 2), result1("?rv"));
    try std.testing.expectEqual(@as(?usize, 5), result1("o??v???y"));
    try std.testing.expectEqual(@as(?usize, 4), result1("??bg?v??"));
    try std.testing.expectEqual(@as(?usize, 1), result1("??b?????"));
    try std.testing.expectEqual(@as(?usize, 1), result1("???"));
}

test "part 2 example" {}
