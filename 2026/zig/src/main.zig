const std = @import("std");

const days = .{
    @import("day1.zig"),
    @import("day2.zig"),
    @import("day3.zig"),
};

fn runPart(comptime f: anytype, allocator: std.mem.Allocator, input: []const u8) ?usize {
    const info = @typeInfo(@TypeOf(f)).@"fn";
    if (info.param_types.len == 2) return f(allocator, input);
    return f(input);
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    inline for (days, 1..) |day, i| {
        // build.zig imports {"../assert/" ++ @typeName(day) ++ ".txt"} as @typeName(day).
        const input = @embedFile(@typeName(day));
        inline for (.{ "result1", "result2" }, 1..) |name, part| {
            const start = std.Io.Clock.awake.now(init.io);
            const result = runPart(@field(day, name), allocator, input);
            const elapsedNs = start.durationTo(std.Io.Clock.awake.now(init.io)).nanoseconds;
            const elapsedUs: f64 = @as(f64, @floatFromInt(@as(i64, @intCast(elapsedNs)))) / std.time.ns_per_us;

            if (result) |value| {
                std.debug.print("day{d}.{d}: {d} ({d:.3}µs)\n", .{ i, part, value, elapsedUs });
            } else {
                std.debug.print("day{d}.{d}: TODO ({d:.3}µs)\n", .{ i, part, elapsedUs });
            }
        }
    }
}

test {
    _ = days;
}
