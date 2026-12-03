const std = @import("std");

const Map = struct {
    raw: []const u8,
    width: usize,
    height: usize,

    const Tree = '#';
    const Return = u32;

    fn init(input: []const u8) Map {
        // calc w h
        // (x + 1) * x = input.len
        // x^2 + x - input.len = 0
        // x = ( sqr (1 + 4 * input.len) - 1 ) / 2

        const x = std.math.sqrt(1 + 4 * input.len) / 2; // simplified for usize

        return .{
            .raw = input,
            .width = x,
            .height = x,
        };
    }

    fn isTree(self: *const Map, x: usize, y: usize) bool {
        const index = y * (self.width + 1) + x;
        const tree = self.raw[index] == Map.Tree;
        // std.debug.print("x={} y={} index={} char={c}, isTree={}\n", .{ x, y, index, self.raw[index], tree });
        return tree;
    }

    fn isSquare(self: *const Map, x: usize, y: usize, size: usize) u1 {
        if (self.isTree(x + size, y) and
            self.isTree(x, y + size) and
            self.isTree(x + size, y + size))
        {
            return 1;
        }
        return 0;
    }

    fn isSquareRotate(self: *const Map, x: usize, y: usize, size: usize, rotate: usize) u1 {
        // std.debug.print("x={}({}) y={}({}) size={} rotate={}\n", .{ x, self.width, y, self.height, size, rotate });
        if (x + size > self.width + rotate or // x + size - rotate > width
            x < rotate // x - rotate < 0
        ) {
            return 0;
        }
        if (self.isTree(x + size - rotate, y + rotate) and
            self.isTree(x - rotate, y + size - rotate) and
            self.isTree(x + size - rotate * 2, y + size))
        {
            return 1;
        }
        return 0;
    }

    fn calcPointSquares(self: *const Map, x: usize, y: usize) Return {
        const maxSize = @min(self.height - y, self.width - x);
        var count: u32 = 0;
        for (1..maxSize) |size| {
            count += self.isSquare(x, y, size);
        }
        return count;
    }

    fn calcPointSquaresWithRotate(self: *const Map, x: usize, y: usize) Return {
        const maxSize = @min(self.height - y, self.width - x);
        var count: u32 = 0;
        for (1..maxSize) |size| {
            count += self.isSquare(x, y, size);
        }
        if (x > 0) {
            for (2..self.height - y) |size| {
                for (1..size) |r| {
                    const s = self.isSquareRotate(x, y, size, r);
                    // std.debug.print("x={}({}) y={}({}) size={} rotate={} = {}\n", .{ x, self.width, y, self.height, size, r, s });
                    count += s;
                }
            }
        }
        return count;
    }

    fn calcSquares(self: *const Map, comptime calcPointSquaresFn: fn (self: *const Map, x: usize, y: usize) Return) Return {
        var count: u32 = 0;
        for (0..self.height - 1) |h| {
            for (0..self.width - 1) |w| {
                if (self.isTree(w, h)) {
                    count += calcPointSquaresFn(self, w, h);
                }
            }
        }
        return count;
    }
};

pub fn result1(input: []const u8) ?usize {
    const map: Map = .init(input);
    return map.calcSquares(Map.calcPointSquares);
}

pub fn result2(input: []const u8) ?usize {
    const map: Map = .init(input);
    return map.calcSquares(Map.calcPointSquaresWithRotate);
}

test "part 1 example" {
    // std.debug.print("\n", .{});
    // Each of these small maps contains one square.
    try std.testing.expectEqual(@as(?usize, 1), result1(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));

    try std.testing.expectEqual(@as(?usize, 1), result1(
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ));

    try std.testing.expectEqual(@as(?usize, 1), result1(
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ));

    try std.testing.expectEqual(@as(?usize, 1), result1(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));

    // These maps each contain two squares.
    try std.testing.expectEqual(@as(?usize, 2), result1(
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ));

    try std.testing.expectEqual(@as(?usize, 2), result1(
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ));

    try std.testing.expectEqual(@as(?usize, 2), result1(
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ));

    try std.testing.expectEqual(@as(?usize, 2), result1(
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ));

    // Four small squares and one large one.
    try std.testing.expectEqual(@as(?usize, 5), result1(
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ));

    // Every corner pair of a 5x5 grid of trees.
    try std.testing.expectEqual(@as(?usize, 30), result1(
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ));
}

test "isSquareRotate finds a rotated square away from the left edge" {
    const map: Map = .init(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    );
    // corners: (4,1) (6,2) (3,3) (5,4) — a square of side sqrt(5)
    try std.testing.expectEqual(1, map.isSquareRotate(4, 1, 3, 1));
}

test "part 2 example" {
    // Each of these maps contains one square (now at any rotation).
    try std.testing.expectEqual(@as(?usize, 1), result2(
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ));

    try std.testing.expectEqual(@as(?usize, 1), result2(
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ));

    try std.testing.expectEqual(@as(?usize, 1), result2(
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ));

    try std.testing.expectEqual(@as(?usize, 1), result2(
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ));

    // These maps each contain six squares (four small, a medium, a large).
    try std.testing.expectEqual(@as(?usize, 6), result2(
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ));

    try std.testing.expectEqual(@as(?usize, 6), result2(
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ));

    try std.testing.expectEqual(@as(?usize, 5), result2(
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ));

    // Every square of a 7x7 grid of trees.
    try std.testing.expectEqual(@as(?usize, 196), result2(
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ));
}
