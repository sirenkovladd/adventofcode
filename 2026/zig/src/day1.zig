const std = @import("std");

const counts_len = 1000;

const Top3 = struct {
    counts: [counts_len]u16 = @splat(0),
    bestIds: [3]usize = .{ 0, 1, 2 },
    worstSlot: usize = 0,

    fn init() Top3 {
        var self = Top3{};
        self.worstSlot = self.indexOfWorst();
        return self;
    }

    fn add(self: *Top3, id: usize) !void {
        self.counts[id] = try std.math.add(u16, self.counts[id], 1);
    }

    fn select(self: *Top3) void {
        self.worstSlot = self.indexOfWorst();
        for (self.counts[3..], 3..) |count, id| {
            self.offer(id, count);
        }
    }

    fn offer(self: *Top3, id: usize, count: u16) void {
        const worstCount = self.counts[self.bestIds[self.worstSlot]];
        const worstId = self.bestIds[self.worstSlot];
        if (count > worstCount or (count == worstCount and id < worstId)) {
            self.bestIds[self.worstSlot] = id;
            self.worstSlot = self.indexOfWorst();
        }
    }

    fn indexOfWorst(self: *const Top3) usize {
        var worstSlot: usize = 0;
        var worstCount: u16 = self.counts[self.bestIds[0]];
        var worstId: usize = self.bestIds[0];
        for (self.bestIds[1..], 1..) |id, slot| {
            const count = self.counts[id];
            if (count < worstCount or (count == worstCount and id > worstId)) {
                worstSlot = slot;
                worstCount = count;
                worstId = id;
            }
        }
        return worstSlot;
    }

    fn product(self: *const Top3) usize {
        return self.bestIds[0] * self.bestIds[1] * self.bestIds[2];
    }
};

pub fn result1(input: []const u8) ?usize {
    var top3 = Top3.init();

    var tokens = std.mem.tokenizeScalar(u8, input, '\n');
    while (tokens.next()) |token| {
        const value = std.mem.trim(u8, token, "\r");
        if (value.len == 0) continue;
        const id = std.fmt.parseInt(u16, value, 10) catch return null;
        if (id >= counts_len) return null;
        top3.add(id) catch return null;
    }

    top3.select();
    return top3.product();
}

pub fn result2(input: []const u8) ?usize {
    _ = input;
    return null;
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

test "part 2 is still TODO" {
    try std.testing.expectEqual(@as(?usize, null), result2(""));
}
