const std = @import("std");

const Result = u64;

/// The input is a handful of number rows plus one operator row.
const max_lines = 5;

/// Splits the input into its lines (each row is one block of numbers).
fn splitLines(input: []const u8, lines: *[max_lines][]const u8) usize {
    var lineIt = std.mem.splitScalar(u8, input, '\n');
    var count: usize = 0;
    while (lineIt.next()) |line| {
        lines[count] = line;
        count += 1;
    }
    return count;
}

/// One token iterator per number row; the operators are the last line.
fn rowIterators(lines: *[max_lines][]const u8, count: usize, its: *[max_lines]std.mem.TokenIterator(u8, .scalar)) std.mem.TokenIterator(u8, .scalar) {
    for (lines[0 .. count - 1], 0..) |line, i| {
        its[i] = std.mem.tokenizeScalar(u8, line, ' ');
    }
    return std.mem.tokenizeScalar(u8, lines[count - 1], ' ');
}

fn calculate1(input: []const u8) Result {
    var lines: [max_lines][]const u8 = undefined;
    const count = splitLines(input, &lines);

    var its: [max_lines]std.mem.TokenIterator(u8, .scalar) = undefined;
    var ops = rowIterators(&lines, count, &its);

    var res: Result = 0;
    while (ops.next()) |op| {
        var val: Result = if (op[0] == '*') 1 else 0;
        for (its[0 .. count - 1]) |*it| {
            const number = std.fmt.parseInt(Result, it.next() orelse unreachable, 10) catch unreachable;
            if (op[0] == '*') val *= number else val += number;
        }
        res += val;
    }
    return res;
}

fn calculate2(input: []const u8) Result {
    var lines: [max_lines][]const u8 = undefined;
    const count = splitLines(input, &lines);

    var width: usize = 0;
    for (lines[0..count]) |line| width = @max(width, line.len);

    var res: Result = 0;
    var column: usize = 0;
    while (column < width) {
        // A column that is blank everywhere separates two problems.
        if (isBlankColumn(lines[0..count], column)) {
            column += 1;
            continue;
        }
        const start = column;
        while (column < width and !isBlankColumn(lines[0..count], column)) column += 1;

        // The operator of the problem sits somewhere on the last line.
        var op: u8 = 0;
        const op_line = lines[count - 1];
        if (start < op_line.len) {
            for (op_line[start..@min(column, op_line.len)]) |ch| {
                if (ch != ' ') op = ch;
            }
        }
        if (op == 0) unreachable;

        // Every character column of the problem, read from the top row down,
        // is one number: the digits are written vertically.
        var val: Result = if (op == '*') 1 else 0;
        for (start..column) |c| {
            var digits: [max_lines]u8 = undefined;
            var k: usize = 0;
            for (lines[0 .. count - 1]) |line| {
                if (c >= line.len) continue;
                if (line[c] == ' ') continue;
                digits[k] = line[c];
                k += 1;
            }
            if (k == 0) continue;
            const number = std.fmt.parseInt(Result, digits[0..k], 10) catch unreachable;
            if (op == '*') val *= number else val += number;
        }
        res += val;
    }
    return res;
}

fn isBlankColumn(lines: []const []const u8, column: usize) bool {
    for (lines) |line| {
        if (column < line.len and line[column] != ' ') return false;
    }
    return true;
}

pub fn result1(input: []const u8) Result {
    return calculate1(input); // 4648618073226
}

pub fn result2(input: []const u8) Result {
    return calculate2(input); // 7329921182115
}

const test_example =
    \\123 328  51 64 
    \\ 45 64  387 23 
    \\  6 98  215 314
    \\*   +   *   +  
;

test "example test 1" {
    const expect = std.testing.expectEqual;

    try expect(4277556, calculate1(test_example));
}

test "example test 2" {
    const expect = std.testing.expectEqual;

    try expect(3263827, calculate2(test_example));
}
