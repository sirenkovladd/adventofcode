const std = @import("std");

const counts_len = 1000;

const Top3 = struct {
    counts: [counts_len]u16 = @splat(0),

    /// Three most common: a bigger count wins.
    fn betterHighest(a: u16, b: u16) bool {
        return a > b;
    }

    /// Three least common: a smaller count wins.
    fn betterLowest(a: u16, b: u16) bool {
        return a < b;
    }

    fn add(self: *Top3, id: usize) !void {
        self.counts[id] = try std.math.add(u16, self.counts[id], 1);
    }

    /// Slot holding the least desirable entry.
    fn indexOfWorst(self: *const Top3, bestIds: *const [3]usize, better: *const fn (a: u16, b: u16) bool) usize {
        var worstSlot: usize = 0;
        var worstCount: u16 = self.counts[bestIds[0]];
        for (bestIds[1..], 1..) |id, slot| {
            const count = self.counts[id];
            if (better(worstCount, count)) {
                worstSlot = slot;
                worstCount = count;
            }
        }
        return worstSlot;
    }

    /// Fills bestIds and returns the product of the three winning ids.
    fn select(self: *const Top3, bestIds: *[3]usize, better: *const fn (a: u16, b: u16) bool) !usize {
        var filled: usize = 0;
        var worstSlot: usize = 0;

        for (self.counts, 0..) |count, id| {
            if (count == 0) continue;

            if (filled < 3) {
                bestIds[filled] = id;
                filled += 1;
                if (filled == 3) worstSlot = self.indexOfWorst(bestIds, better);
                continue;
            }

            if (better(count, self.counts[bestIds[worstSlot]])) {
                bestIds[worstSlot] = id;
                worstSlot = self.indexOfWorst(bestIds, better);
            }
        }

        if (filled < 3) return error.NotEnoughDistinctIds;
        return bestIds[0] * bestIds[1] * bestIds[2];
    }
};

fn topThree(input: []const u8, better: *const fn (a: u16, b: u16) bool) ?usize {
    var top3: Top3 = .{};

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        const value = std.mem.trim(u8, token, "\r");
        if (value.len == 0) continue;
        const id = std.fmt.parseInt(u16, value, 10) catch return null;
        if (id >= counts_len) return null;
        top3.add(id) catch return null;
    }

    var bestIds: [3]usize = undefined;
    return top3.select(&bestIds, better) catch null;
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

test "fewer than three distinct ids yields null" {
    try std.testing.expectEqual(@as(?usize, null), result1("5\n5\n"));
}
