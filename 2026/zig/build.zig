const std = @import("std");

fn inputPath(b: *std.Build, day: u8) []const u8 {
    const io = std.Io.Threaded.global_single_threaded.io();
    const local = std.fmt.allocPrint(b.allocator, "../assert/day{d}.local.txt", .{day}) catch @panic("OOM");
    const sample = std.fmt.allocPrint(b.allocator, "../assert/day{d}.txt", .{day}) catch @panic("OOM");
    const has_local = blk: {
        std.Io.Dir.cwd().access(io, local, .{}) catch break :blk false;
        break :blk true;
    };
    return if (has_local) local else sample;
}

fn addInputs(b: *std.Build, m: *std.Build.Module) void {
    var day: u8 = 1;
    while (day <= 25) : (day += 1) {
        const name = std.fmt.allocPrint(b.allocator, "day{d}", .{day}) catch @panic("OOM");
        m.addAnonymousImport(name, .{
            .root_source_file = b.path(inputPath(b, day)),
        });
    }
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    addInputs(b, root_mod);

    const exe = b.addExecutable(.{
        .name = "aoc2026",
        .root_module = root_mod,
    });
    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());

    const test_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    addInputs(b, test_mod);
    const unit_tests = b.addTest(.{
        .root_module = test_mod,
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
}
