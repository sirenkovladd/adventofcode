const std = @import("std");

const days = @import("build:days").days;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    for (&days) |day| {
        for (day.parts) |part| {
            const start = std.Io.Clock.awake.now(init.io);
            const result = part.invoke(allocator, day.input);
            const elapsedNs = start.durationTo(std.Io.Clock.awake.now(init.io)).nanoseconds;
            const elapsedUs: f64 = @as(f64, @floatFromInt(@as(i64, @intCast(elapsedNs)))) / std.time.ns_per_us;

            if (result) |value| {
                std.debug.print("day{d}.{d}: {d} ({d:.3}µs)\n", .{ day.number, part.number, value, elapsedUs });
            } else {
                std.debug.print("day{d}.{d}: TODO ({d:.3}µs)\n", .{ day.number, part.number, elapsedUs });
            }
        }
    }
}

test {
    _ = days;
}
