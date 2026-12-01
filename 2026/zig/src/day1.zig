const std = @import("std");

const counts_len = 1000;

const Top3 = struct {
    counts: [counts_len]u16 = @splat(0),
    seen: [counts_len]bool = @splat(false),
    bestIds: [3]usize = .{ 0, 1, 2 },
    better: *const fn (a: u16, b: u16) bool,

    /// Three most common: a bigger count wins.
    fn betterHighest(a: u16, b: u16) bool {
        return a > b;
    }

    /// Three least common: a smaller count wins.
    fn betterLowest(a: u16, b: u16) bool {
        return a < b;
    }

    fn init(better: *const fn (a: u16, b: u16) bool) Top3 {
        return .{ .better = better };
    }

    fn add(self: *Top3, id: usize) !void {
        self.seen[id] = true;
        self.counts[id] = try std.math.add(u16, self.counts[id], 1);
    }

    fn select(self: *Top3) !void {
        var filled: usize = 0;
        var worstSlot: usize = 0;

        for (self.counts, 0..) |count, id| {
            if (!self.seen[id]) continue;

            if (filled < 3) {
                self.bestIds[filled] = id;
                filled += 1;
                if (filled == 3) worstSlot = self.indexOfWorst();
                continue;
            }

            if (self.better(count, self.counts[self.bestIds[worstSlot]])) {
                self.bestIds[worstSlot] = id;
                worstSlot = self.indexOfWorst();
            }
        }

        if (filled < 3) return error.NotEnoughDistinctIds;
    }

    /// Slot holding the least desirable entry.
    fn indexOfWorst(self: *const Top3) usize {
        var worstSlot: usize = 0;
        var worstCount: u16 = self.counts[self.bestIds[0]];
        for (self.bestIds[1..], 1..) |id, slot| {
            const count = self.counts[id];
            if (self.better(worstCount, count)) {
                worstSlot = slot;
                worstCount = count;
            }
        }
        return worstSlot;
    }

    fn product(self: *const Top3) usize {
        return self.bestIds[0] * self.bestIds[1] * self.bestIds[2];
    }
};

fn topThree(input: []const u8, better: *const fn (a: u16, b: u16) bool) ?usize {
    var top3 = Top3.init(better);

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        const value = std.mem.trim(u8, token, "\r");
        if (value.len == 0) continue;
        const id = std.fmt.parseInt(u16, value, 10) catch return null;
        if (id >= counts_len) return null;
        top3.add(id) catch return null;
    }

    top3.select() catch return null;
    return top3.product();
}

pub fn result1(input: []const u8) ?usize {
    return topThree(input, Top3.betterHighest);
}

pub fn result2(input: []const u8) ?usize {
    return topThree(input, Top3.betterLowest);
}

const test_example =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "part 1 matches puzzle example" {
    try std.testing.expectEqual(186276, result1(test_example).?);
}

test "part 2 matches example (three least common)" {
    try std.testing.expectEqual(193050, result2(test_example).?);
}
