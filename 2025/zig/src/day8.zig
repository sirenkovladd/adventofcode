const std = @import("std");

/// The 20 junction boxes from the puzzle example.
const test_example =
    \\162,817,812
    \\57,618,57
    \\906,360,560
    \\592,479,940
    \\352,342,300
    \\466,668,158
    \\542,29,236
    \\431,825,988
    \\739,650,466
    \\52,470,668
    \\216,146,977
    \\819,987,18
    \\117,168,530
    \\805,96,715
    \\346,949,466
    \\970,615,88
    \\941,993,340
    \\862,61,35
    \\984,92,344
    \\425,690,689
;

const Result = usize;

/// Part one: connect the `pairs` closest boxes, then multiply the sizes of the
/// three largest circuits. The example connects 10 pairs; the input 1000.
fn calculate(allocator: std.mem.Allocator, pairs: usize, input: []const u8) ?Result {
    _ = allocator;
    _ = pairs;
    _ = input;
    return null;
}

pub fn result1(allocator: std.mem.Allocator, input: []const u8) ?Result {
    return calculate(allocator, 1000, input);
}

test "example test 1" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();

    const product = calculate(arena.allocator(), 10, test_example) orelse return error.SkipZigTest;
    try std.testing.expectEqual(@as(Result, 40), product);
}
