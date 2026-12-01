const std = @import("std");

const days = .{
    @import("day1.zig"),
};

const inputs = .{
    @embedFile("day1"),
};

pub fn main(init: std.process.Init) !void {
    inline for (days, inputs, 1..) |day, input, i| {
        inline for (.{ "result1", "result2" }, 1..) |name, part| {
            const result = @field(day, name)(init.gpa, input);
            if (result) |value| {
                std.debug.print("day{d}.{d}: {d}\n", .{ i, part, value });
            } else {
                std.debug.print("day{d}.{d}: TODO\n", .{ i, part });
            }
        }
    }
}

test {
    _ = days;
    _ = inputs;
}
