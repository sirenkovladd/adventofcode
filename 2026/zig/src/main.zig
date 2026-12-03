const std = @import("std");

const days = @import("build:days").days;

/// The parts a day may have, in order: `result1` is part one. A day only runs
/// the ones it declares, so a half-finished day still builds.
const part_names = .{ "result1", "result2" };

/// Runs one part, whether it takes the allocator and whether it reports a
/// non-answer as `null`, as an error, or not at all.
fn invoke(comptime f: anytype, allocator: std.mem.Allocator, input: []const u8) anyerror!?usize {
    const info = @typeInfo(@TypeOf(f)).@"fn";
    const raw = if (info.param_types.len == 2) f(allocator, input) else f(input);
    return switch (@typeInfo(info.return_type.?)) {
        .error_union => try raw,
        else => raw,
    };
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    inline for (days) |day| {
        inline for (part_names, 1..) |name, part| {
            if (@hasDecl(day.module, name)) {
                const start = std.Io.Clock.awake.now(init.io);
                const outcome = invoke(@field(day.module, name), allocator, day.input);
                const elapsedNs = start.durationTo(std.Io.Clock.awake.now(init.io)).nanoseconds;
                const elapsedUs: f64 = @as(f64, @floatFromInt(@as(i64, @intCast(elapsedNs)))) / std.time.ns_per_us;

                if (outcome) |result| {
                    if (result) |value| {
                        std.debug.print("day{d}.{d}: {d} ({d:.3}µs)\n", .{ day.number, part, value, elapsedUs });
                    } else {
                        std.debug.print("day{d}.{d}: TODO ({d:.3}µs)\n", .{ day.number, part, elapsedUs });
                    }
                } else |err| {
                    std.debug.print("day{d}.{d}: error: {t} ({d:.3}µs)\n", .{ day.number, part, err, elapsedUs });
                }
            }
        }
    }
}

test {
    _ = days;
}
