const std = @import("std");

const Result = u64;

const RangeType = u64;
const Range = struct {
    from: RangeType,
    to: RangeType,
};

/// Sorts the ranges and merges the ones that overlap, returning the used
/// prefix of `ranges`.
fn optimizeRanges(ranges: []Range) usize {
    std.mem.sort(Range, ranges, {}, struct {
        fn lessThan(_: void, a: Range, b: Range) bool {
            return a.from < b.from;
        }
    }.lessThan);

    var count: usize = 0;
    for (ranges) |range| {
        if (count > 0 and range.from <= ranges[count - 1].to) {
            ranges[count - 1].to = @max(ranges[count - 1].to, range.to);
        } else {
            ranges[count] = range;
            count += 1;
        }
    }
    return count;
}

fn inAnyRange(value: RangeType, ranges: []const Range) bool {
    for (ranges) |range| {
        if (value >= range.from and value <= range.to) {
            return true;
        }
    }
    return false;
}

fn getRanges(it: *std.mem.SplitIterator(u8, .scalar), ranges: []Range) []Range {
    var i: usize = 0;

    // parse ranges
    while (it.next()) |line| {
        if (line.len == 0) break;
        var range = std.mem.tokenizeScalar(u8, line, '-');
        ranges[i] = .{
            .from = std.fmt.parseInt(RangeType, range.next() orelse unreachable, 10) catch unreachable,
            .to = std.fmt.parseInt(RangeType, range.next() orelse unreachable, 10) catch unreachable,
        };
        i += 1;
    }
    i = optimizeRanges(ranges[0..i]);
    return ranges[0..i];
}

/// The input starts with the ranges, one per line, then a blank line.
fn rangeCount(input: []const u8) usize {
    var i: usize = 0;
    var lineIt = std.mem.splitScalar(u8, input, '\n');
    while (lineIt.next()) |line| {
        if (line.len == 0) break;
        i += 1;
    }
    return i;
}

fn calculate(allocator: std.mem.Allocator, input: []const u8) !Result {
    const ranges = try allocator.alloc(Range, rangeCount(input));
    var lineIt = std.mem.splitScalar(u8, input, '\n');
    const parsedRanges = getRanges(&lineIt, ranges);

    var res: Result = 0;
    while (lineIt.next()) |line| {
        const value = std.fmt.parseInt(RangeType, line, 10) catch unreachable;
        if (inAnyRange(value, parsedRanges)) {
            res += 1;
        }
    }
    return res;
}

fn calculate2(allocator: std.mem.Allocator, input: []const u8) !Result {
    const ranges = try allocator.alloc(Range, rangeCount(input));
    var lineIt = std.mem.splitScalar(u8, input, '\n');
    const parsedRanges = getRanges(&lineIt, ranges);

    var res: Result = 0;
    for (parsedRanges) |range| {
        res += range.to - range.from + 1;
    }
    return res;
}

pub fn result1(allocator: std.mem.Allocator, input: []const u8) !Result {
    return calculate(allocator, input); // 865
}

pub fn result2(allocator: std.mem.Allocator, input: []const u8) !Result {
    return calculate2(allocator, input); // 352556672963116
}

const test_example =
    \\3-5
    \\10-14
    \\16-20
    \\12-18
    \\
    \\1
    \\5
    \\8
    \\11
    \\17
    \\32
;

test "example test 1" {
    const expect = std.testing.expectEqual;

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();

    try expect(3, try calculate(arena.allocator(), test_example));
}

test "example test 2" {
    const expect = std.testing.expectEqual;

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();

    try expect(14, try calculate2(arena.allocator(), test_example));
}
