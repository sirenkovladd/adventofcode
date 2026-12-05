const std = @import("std");

const file_contents = @embedFile("assert/day8.txt");

const Result = u64;
const CoordType = i64; // Use i64 to match Rust and prevent underflow during subtraction
const Point = struct { x: CoordType, y: CoordType, z: CoordType };

const Edge = struct {
    u: usize,
    v: usize,
    dist_sq: u64, // Squared distance

    // Comparator for sorting
    pub fn lessThan(context: void, a: Edge, b: Edge) bool {
        _ = context;
        return a.dist_sq < b.dist_sq;
    }
};

// Disjoint Set Union (DSU) / Union-Find Data Structure
const DSU = struct {
    parent: []usize,
    size: []usize,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, count: usize) !DSU {
        const parent = try allocator.alloc(usize, count);
        const size = try allocator.alloc(usize, count);
        for (0..count) |i| {
            parent[i] = i;
            size[i] = 1;
        }
        return DSU{ .parent = parent, .size = size, .allocator = allocator };
    }

    pub fn deinit(self: *DSU) void {
        self.allocator.free(self.parent);
        self.allocator.free(self.size);
    }

    pub fn find(self: *DSU, i: usize) usize {
        if (self.parent[i] == i) return i;
        // Path compression
        self.parent[i] = self.find(self.parent[i]);
        return self.parent[i];
    }

    pub fn unionSets(self: *DSU, i: usize, j: usize) void {
        const root_i = self.find(i);
        const root_j = self.find(j);
        if (root_i != root_j) {
            // Merge smaller into larger
            if (self.size[root_i] < self.size[root_j]) {
                self.parent[root_i] = root_j;
                self.size[root_j] += self.size[root_i];
            } else {
                self.parent[root_j] = root_i;
                self.size[root_i] += self.size[root_j];
            }
        }
    }
};

fn distanceSquared(p1: Point, p2: Point) u64 {
    const x = p1.x - p2.x;
    const y = p1.y - p2.y;
    const z = p1.z - p2.z;
    // @intCast to ensure we work with unsigned for the square result
    return @as(u64, @intCast(x * x + y * y + z * z));
}

fn calculate(allocator: std.mem.Allocator, input: []const u8) !Result {
    var points = std.ArrayList(Point).empty;
    defer points.deinit(allocator);

    var lineIt = std.mem.splitScalar(u8, input, '\n');
    while (lineIt.next()) |line| {
        if (line.len == 0) continue;
        var coord = std.mem.splitScalar(u8, line, ',');
        const x = try std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10);
        const y = try std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10);
        const z = try std.fmt.parseInt(CoordType, coord.next() orelse unreachable, 10);
        try points.append(allocator, Point{ .x = x, .y = y, .z = z });
    }

    const n = points.items.len;
    var edges = std.ArrayList(Edge).empty;
    defer edges.deinit(allocator);

    // Generate all pairs
    for (0..n) |i| {
        for (i + 1..n) |j| {
            const d2 = distanceSquared(points.items[i], points.items[j]);
            try edges.append(allocator, Edge{ .u = i, .v = j, .dist_sq = d2 });
        }
    }

    // Sort by smallest distance (Min-Heap equivalent)
    std.mem.sort(Edge, edges.items, {}, Edge.lessThan);

    var dsu = try DSU.init(allocator, n);
    defer dsu.deinit();

    // Logic from Rust: take exactly 'points.len()' edges and join them
    // Note: Rust code `.take(points.len())` implies taking N edges.
    const edges_to_take = @min(n, edges.items.len);

    for (0..edges_to_take) |i| {
        const edge = edges.items[i];
        dsu.unionSets(edge.u, edge.v);
    }

    // Collect sizes of disjoint sets
    var sizes = std.ArrayList(usize).empty;
    defer sizes.deinit(allocator);

    for (0..n) |i| {
        // Only count the size if it is a root node to avoid duplicates
        if (dsu.parent[i] == i) {
            try sizes.append(allocator, dsu.size[i]);
        }
    }

    // Sort sizes descending
    std.mem.sort(usize, sizes.items, {}, std.sort.desc(usize));

    // Multiply top 3
    var res: Result = 1;
    for (0..3) |i| {
        if (i < sizes.items.len) {
            res *= sizes.items[i];
        }
    }

    return res;
}

pub fn result1() !Result {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    return try calculate(allocator, file_contents);
}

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
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    // Rust example expects 40 for Part 1 (based on your snippet text, though code says 45 in rstest?
    // Wait, the Rust test block says: case::example(EXAMPLE, "45").
    // I will assert 45 to match the Rust test case provided.)
    try expect(45, try calculate(allocator, test_example));
}
