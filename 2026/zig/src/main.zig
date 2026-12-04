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
    var buffer: [1024]u8 = undefined;
    var stdout = std.Io.File.stdout().writer(init.io, &buffer);
    const writer = &stdout.interface;

    const allocator = init.arena.allocator();
    inline for (days) |day| {
        inline for (part_names, 1..) |name, part| {
            if (@hasDecl(day.module, name)) {
                const start = std.Io.Clock.awake.now(init.io);
                const outcome = invoke(@field(day.module, name), allocator, day.input);
                const elapsedNs: u64 = @intCast(start.durationTo(std.Io.Clock.awake.now(init.io)).nanoseconds);
                var time_buf: [16]u8 = undefined;
                const time = formatDuration(&time_buf, elapsedNs);

                if (outcome) |result| {
                    if (result) |value| {
                        try writer.print("day{d}.{d}: {d} ({s})\n", .{ day.number, part, value, time });
                    } else {
                        try writer.print("day{d}.{d}: TODO ({s})\n", .{ day.number, part, time });
                    }
                } else |err| {
                    try writer.print("day{d}.{d}: error: {t} ({s})\n", .{ day.number, part, err, time });
                }
                try writer.flush();
            }
        }
    }
}

/// The largest unit that keeps the number under 1000: 834ns, 370.417µs,
/// 29.376ms, 1.234s.
fn formatDuration(buf: []u8, ns: u64) []const u8 {
    const value: f64 = @floatFromInt(ns);
    if (ns < std.time.ns_per_us) return std.fmt.bufPrint(buf, "{d}ns", .{ns}) catch "?ns";
    if (ns < std.time.ns_per_ms) return std.fmt.bufPrint(buf, "{d:.3}µs", .{value / std.time.ns_per_us}) catch "?µs";
    if (ns < std.time.ns_per_s) return std.fmt.bufPrint(buf, "{d:.3}ms", .{value / std.time.ns_per_ms}) catch "?ms";
    return std.fmt.bufPrint(buf, "{d:.3}s", .{value / std.time.ns_per_s}) catch "?s";
}

test {
    _ = days;
}

test "formatDuration picks the unit" {
    var buf: [16]u8 = undefined;
    try std.testing.expectEqualStrings("0ns", formatDuration(&buf, 0));
    try std.testing.expectEqualStrings("999ns", formatDuration(&buf, 999));
    try std.testing.expectEqualStrings("1.000µs", formatDuration(&buf, 1_000));
    try std.testing.expectEqualStrings("370.417µs", formatDuration(&buf, 370_417));
    try std.testing.expectEqualStrings("1.000ms", formatDuration(&buf, 1_000_000));
    try std.testing.expectEqualStrings("29.376ms", formatDuration(&buf, 29_375_792));
    try std.testing.expectEqualStrings("1.000s", formatDuration(&buf, 1_000_000_000));
}
