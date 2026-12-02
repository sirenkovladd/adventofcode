const std = @import("std");

/// Inputs live in "../assert/dayN.txt" and are imported into the day modules as
/// "dayN", so `@embedFile(@typeName(@import("dayN.zig")))` finds the right file
/// without anything listing the days twice.
const input_dir = "../assert";
const input_prefix = "day";
const input_ext = ".txt";

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    addDayInputs(b, root_mod);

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
    addDayInputs(b, test_mod);
    const unit_tests = b.addTest(.{
        .root_module = test_mod,
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
}

/// Imports every "<input_dir>/dayN.txt" as "dayN".
fn addDayInputs(b: *std.Build, m: *std.Build.Module) void {
    const io = b.graph.io;
    const dir_path = b.pathJoin(&.{ std.fs.path.dirname(@src().file) orelse ".", input_dir });

    // Adding or deleting an input has to re-run this script; a cached run would
    // keep serving the old import table.
    b.dependOnDirectoryContents(b.path(dir_path));

    var dir = std.Io.Dir.cwd().openDir(io, dir_path, .{ .iterate = true }) catch |err| {
        std.debug.panic("open {q}: {t} (run `zig build` from the directory holding build.zig)", .{ dir_path, err });
    };
    defer dir.close(io);

    var it = dir.iterate();
    while (it.next(io) catch |err| {
        std.debug.panic("iterate {q}: {t}", .{ dir_path, err });
    }) |entry| {
        if (entry.kind != .file and entry.kind != .sym_link) continue;
        if (!std.mem.endsWith(u8, entry.name, input_ext)) continue;

        const stem = entry.name[0 .. entry.name.len - input_ext.len];
        if (stem.len <= input_prefix.len) continue;
        if (!std.mem.startsWith(u8, stem, input_prefix)) continue;
        const digits = stem[input_prefix.len..];
        if (!allDigits(digits)) continue;

        m.addAnonymousImport(stem, .{
            .root_source_file = b.path(b.pathJoin(&.{ dir_path, entry.name })),
        });
    }
}

fn allDigits(text: []const u8) bool {
    for (text) |ch| if (!std.ascii.isDigit(ch)) return false;
    return text.len > 0;
}
