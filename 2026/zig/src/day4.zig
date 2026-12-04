const std = @import("std");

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

fn calcRow(input: []const u8, buf: []u8) usize {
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

    var buf: [100]u8 = undefined;
    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        sum += calcRow(token, buf[0..]);
    }

    return sum;
}

pub fn result2(allocator: std.mem.Allocator, input: []const u8) !usize {
    const clearInput = try allocator.alloc(u8, input.len);
    defer allocator.free(clearInput);

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    var i: usize = 0;
    while (tokens.next()) |token| {
        @memcpy(clearInput[i .. i + token.len], token);
        i += token.len;
    }

    const buf = try allocator.alloc(u8, i);
    defer allocator.free(buf);
    return calcRow(clearInput[0..i], buf);
}

test "part 1 example" {
    // The six barcodes from the puzzle; their minimums add up to 16
    // (3 + 2 + 5 + 4 + 1 + 1).
    try std.testing.expectEqual(16, result1(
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
    try std.testing.expectEqual(3, result1("rgbrgbrgbr"));
    try std.testing.expectEqual(2, result1("?rv"));
    try std.testing.expectEqual(5, result1("o??v???y"));
    try std.testing.expectEqual(4, result1("??bg?v??"));
    try std.testing.expectEqual(1, result1("??b?????"));
    try std.testing.expectEqual(1, result1("???"));
}

test "part 2 example" {
    // Not a list at all: one barcode with stray newlines in it, and 16
    // instructions once the newlines are gone.
    try std.testing.expectEqual(16, result2(std.testing.allocator,
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    ));
}

test "part 2 example, newlines already removed" {
    // The same barcode as the puzzle prints it, so the answer must not depend
    // on there being newlines to strip.
    try std.testing.expectEqual(16, result2(std.testing.allocator, "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"));
}
