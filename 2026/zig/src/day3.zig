const std = @import("std");

const Map = struct {
    raw: []const u8,
    size: usize,

    const Tree = '#';

    /// Rows are `size` wide, separated by '\n'; only the last one may omit it.
    fn parse(input: []const u8) !Map {
        if (input.len == 0) return error.EmptyInput;

        const size = std.math.sqrt(input.len);
        // `size * (size + 1)` bytes if the last row ends in a newline, one less
        // if it does not. Anything else is not a `size` x `size` map.
        if (input.len != size * (size + 1) - 1 and input.len != size * (size + 1)) return error.NotSquare;
        for (0..size) |row| {
            const end = row * (size + 1) + size;
            if (row == size - 1 and end == input.len) continue;
            if (end >= input.len or input[end] != '\n') return error.NotSquare;
        }

        return .{ .raw = input, .size = size };
    }

    fn isTree(self: *const Map, x: usize, y: usize) bool {
        std.debug.assert(x < self.size and y < self.size);
        const index = y * (self.size + 1) + x;
        // std.debug.print("x={} y={} index={} char={c}, isTree={}\n", .{ x, y, index, self.raw[index], self.raw[index] == Tree });
        return self.raw[index] == Tree;
    }

    /// The other three corners of a grid-aligned square of `side`.
    fn hasSquare(self: *const Map, x: usize, y: usize, side: usize) bool {
        return self.isTree(x + side, y) and
            self.isTree(x, y + side) and
            self.isTree(x + side, y + side);
    }

    /// The three corners other than (x, y) of a rotated square. `box` is the side
    /// of the square's bounding box, `rotate` how far the box leans: the corners
    /// are (x, y), (x + box - rotate, y + rotate), (x - rotate, y + box - rotate)
    /// and (x + box - 2 * rotate, y + box).
    fn hasRotatedSquare(self: *const Map, x: usize, y: usize, box: usize, rotate: usize) bool {
        std.debug.assert(x >= rotate and x + box - rotate < self.size and y + box < self.size);
        // std.debug.print("x={}({}) y={}({}) box={} rotate={}\n", .{ x, self.size, y, self.size, box, rotate });
        return self.isTree(x + box - rotate, y + rotate) and
            self.isTree(x - rotate, y + box - rotate) and
            self.isTree(x + box - 2 * rotate, y + box);
    }

    /// Squares with (x, y) as their top corner, grid-aligned only.
    fn countAlignedFrom(self: *const Map, x: usize, y: usize) usize {
        var count: usize = 0;
        for (1..@min(self.size - y, self.size - x)) |side| {
            if (self.hasSquare(x, y, side)) count += 1;
        }
        return count;
    }

    /// Squares with (x, y) as their top corner, at any rotation.
    fn countRotatedFrom(self: *const Map, x: usize, y: usize) usize {
        var count = self.countAlignedFrom(x, y);
        // A rotated square always leans left of its top corner, so x == 0 has none.
        if (x == 0) return count;

        // Not `@min(size - y, size - x)` like the aligned loop: the bounding box
        // hangs left of the top corner, so it can be wider than `size - x` and
        // still fit. For a given box, the rotations that keep the corners on the
        // grid are `[max(1, x + box + 1 - size), min(box - 1, x)]`: below the
        // first the right corner runs off the row, above the second the left one
        // runs off the map.
        for (2..self.size - y) |box| {
            const lowest = @max(1, x + box + 1 -| self.size);
            const highest = @min(box - 1, x);
            if (lowest > highest) continue;
            for (lowest..highest + 1) |rotate| {
                // std.debug.print("x={}({}) y={}({}) box={} rotate={} = {}\n", .{ x, self.size, y, self.size, box, rotate, self.hasRotatedSquare(x, y, box, rotate) });
                if (self.hasRotatedSquare(x, y, box, rotate)) count += 1;
            }
        }
        return count;
    }

    fn countAll(self: *const Map, comptime fromAnchor: fn (self: *const Map, x: usize, y: usize) usize) usize {
        var count: usize = 0;
        for (0..self.size - 1) |y| {
            for (0..self.size - 1) |x| {
                if (self.isTree(x, y)) count += fromAnchor(self, x, y);
            }
        }
        return count;
    }
};

pub fn result1(input: []const u8) !usize {
    const map = try Map.parse(input);
    return map.countAll(Map.countAlignedFrom);
}

pub fn result2(input: []const u8) !usize {
    const map = try Map.parse(input);
    return map.countAll(Map.countRotatedFrom);
}

test "part 1 example" {
    // std.debug.print("\n", .{});
    // Each of these small maps contains one square.
    try std.testing.expectEqual(1, try result1(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));

    try std.testing.expectEqual(1, try result1(
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ));

    try std.testing.expectEqual(1, try result1(
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ));

    try std.testing.expectEqual(1, try result1(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));

    // These maps each contain two squares.
    try std.testing.expectEqual(2, try result1(
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ));

    try std.testing.expectEqual(2, try result1(
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ));

    try std.testing.expectEqual(2, try result1(
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ));

    try std.testing.expectEqual(2, try result1(
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ));

    // Four small squares and one large one.
    try std.testing.expectEqual(5, try result1(
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ));

    // Every corner pair of a 5x5 grid of trees.
    try std.testing.expectEqual(30, try result1(
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ));
}

test "a row of the wrong width is rejected" {
    try std.testing.expectError(error.NotSquare, result1(
        \\#...
        \\#...
        \\....
        \\....
        \\....
    ));
    try std.testing.expectError(error.EmptyInput, result1(""));
}

test "hasRotatedSquare finds a rotated square away from the left edge" {
    const map = try Map.parse(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    );
    // corners: (4,1) (6,2) (3,3) (5,4) — a square of side sqrt(5)
    try std.testing.expect(map.hasRotatedSquare(4, 1, 3, 1));
}

test "part 2 example" {
    // Each of these maps contains one square (now at any rotation).
    try std.testing.expectEqual(1, try result2(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));

    try std.testing.expectEqual(1, try result2(
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ));

    try std.testing.expectEqual(1, try result2(
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ));

    try std.testing.expectEqual(1, try result2(
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ));

    // These maps each contain six squares (four small, a medium, a large).
    try std.testing.expectEqual(6, try result2(
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ));

    try std.testing.expectEqual(6, try result2(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ));

    try std.testing.expectEqual(5, try result2(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));

    // Every square of a 7x7 grid of trees.
    try std.testing.expectEqual(196, try result2(
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ));
}
