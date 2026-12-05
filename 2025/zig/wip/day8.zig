const std = @import("std");

const file_contents = @embedFile("assert/day8.txt");
const lines = q: {
    @setEvalBranchQuota(100000);
    var i: usize = 0;
    var lineIt = std.mem.splitScalar(u8, file_contents, '\n');
    while (lineIt.next()) |line| {
        if (line.len == 0) break;
        i += 1;
    }
    break :q i;
};

const Result = u64;
const CoordType = u32;
const Distance = f64;
const Point = @Vector(3, CoordType);

fn distance(p1: Point, p2: Point) Distance {
    const H = std.meta.Int(.unsigned, @typeInfo(CoordType).int.bits * 2);
    const v1 = std.math.pow(H, if (p1[0] < p2[0]) p2[0] - p1[0] else p1[0] - p2[0], 2);
    const v2 = std.math.pow(H, if (p1[1] < p2[1]) p2[1] - p1[1] else p1[1] - p2[1], 2);
    const v3 = std.math.pow(H, if (p1[2] < p2[2]) p2[2] - p1[2] else p1[2] - p2[2], 2);
    const v = v1 + v2 + v3;
    return std.math.sqrt(@as(Distance, @floatFromInt(v)));
}

fn pointInCircuit(point: u16, circuit: std.ArrayList(u16)) bool {
    for (circuit.items) |p| {
        if (std.meta.eql(p, point)) {
            return true;
        }
    }
    return false;
}

fn calculate(comptime maxPoints: usize, comptime connections: usize, input: []const u8) !Result {
    var points: [maxPoints]Point = undefined;
    var lineIt = std.mem.splitScalar(u8, input, '\n');
    {
        var i: usize = 0;
        while (lineIt.next()) |line| {
            // std.debug.print("{s}\n", .{line});
            var coord = std.mem.splitScalar(u8, line, ',');
            const p1 = std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10) catch unreachable;
            const p2 = std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10) catch unreachable;
            const p3 = std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10) catch unreachable;

            const p = Point{ p1, p2, p3 };
            points[i] = p;
            i += 1;
        }
    }

    var pairs: [maxPoints * (maxPoints - 1)]struct { dis: Distance, ind: u32 } = undefined;
    var ipairs: usize = 0;
    for (0..maxPoints - 1) |j| {
        for (j + 1..maxPoints) |k| {
            const d = distance(points[j], points[k]);
            pairs[ipairs] = .{ .dis = d, .ind = @as(u32, @intCast(j)) << 16 | @as(u32, @intCast(k)) };
            // std.debug.print("{d} {d} {d} {d} {d} {}\n", .{ d, points[j], points[k], pairs[ipairs].ind, pairs[ipairs].ind >> 16, pairs[ipairs].ind & 0xffff });
            ipairs += 1;
        }
    }
    std.debug.print("{d}\n", .{ipairs});
    std.mem.sort(@TypeOf(pairs[0]), pairs[0..ipairs], {}, struct {
        fn lessThan(_: void, a: @TypeOf(pairs[0]), b: @TypeOf(pairs[0])) bool {
            return a.dis < b.dis;
        }
    }.lessThan);

    var buf: [100000]u8 = undefined;
    var fba = std.heap.FixedBufferAllocator.init(&buf);
    const allocator = fba.allocator();

    var circuits: std.ArrayList(std.ArrayList(u16)) = .empty;
    try circuits.ensureTotalCapacity(allocator, 50);

    {
        var pairj: usize = 0;
        var con: usize = 0;
        c: while (con < (@min(maxPoints - 1, connections))) {
            const p1: u16 = @truncate(pairs[pairj].ind >> 16);
            const p2: u16 = @truncate(pairs[pairj].ind & 0xffff);
            pairj += 1;
            // std.debug.print("{d} {d} {d}\n", .{ smallest[0], points[p1], points[p2] });
            for (circuits.items, 0..) |*ci, i| {
                if (pointInCircuit(p1, ci.*)) {
                    if (pointInCircuit(p2, ci.*)) {
                        continue :c;
                    }
                    con += 1;
                    for (circuits.items[i + 1 ..], i + 1..) |ci2, j| {
                        if (pointInCircuit(p2, ci2)) {
                            try ci.appendSlice(allocator, ci2.items);
                            var v = circuits.swapRemove(j);
                            v.deinit(allocator);
                            continue :c;
                        }
                    }
                    try ci.append(allocator, p2);
                    con += 1;
                    continue :c;
                }
                if (pointInCircuit(p2, ci.*)) {
                    con += 1;
                    for (circuits.items[i + 1 ..], i + 1..) |ci2, j| {
                        if (pointInCircuit(p1, ci2)) {
                            try ci.appendSlice(allocator, ci2.items);
                            var v = circuits.swapRemove(j);
                            v.deinit(allocator);
                            continue :c;
                        }
                    }
                    try ci.append(allocator, p1);
                    continue :c;
                }
            }
            var newCircuit = std.ArrayList(u16).empty;
            try newCircuit.appendSlice(allocator, &.{ p1, p2 });
            try circuits.append(allocator, newCircuit);
            con += 1;
        }
    }

    std.debug.print("\n", .{});
    for (circuits.items) |circuit| {
        for (circuit.items) |p| {
            std.debug.print("{d} ", .{points[p]});
        }
        std.debug.print("\n", .{});
    }

    var res: Result = 1;
    for (0..3) |i| {
        var max: struct { len: usize, pos: usize } = .{ .len = circuits.items[i].items.len, .pos = i };
        for (i + 1..circuits.items.len) |j| {
            if (circuits.items[j].items.len > max.len) {
                max = .{ .len = circuits.items[j].items.len, .pos = j };
            }
        }
        std.debug.print("{d} {d}\n", .{ i, max.len });
        res *= max.len;
        if (max.pos != i) {
            std.mem.swap(std.ArrayList(u16), &circuits.items[i], &circuits.items[max.pos]);
        }
    }

    return res;
}

pub fn result1() !Result {
    return try calculate(lines, 1000, file_contents); // 171503
}

// pub fn result2() Result {
//     return calculate2(maxRanges, file_contents); // 352556672963116
// }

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

test "example test 1" {
    const expect = std.testing.expectEqual;

    try expect(40, try calculate(20, 10, test_example));
}

// test "example test 2" {
//     const expect = std.testing.expectEqual;
//     try expect(14, calculate2(4, test_example));
// }
