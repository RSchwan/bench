const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("bench", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    ///////////////////////////////////////////////////////////////////////////
    // zig build test - Run the tests

    const test_step = b.step("test", "Run tests");
    const test_filter = b.option([]const u8, "test-filter", "Filter tests");
    const mod_test = b.addTest(.{
        .root_module = mod,
        .filters = if (test_filter) |filter| &.{filter} else &.{},
    });
    const mod_test_run = b.addRunArtifact(mod_test);
    test_step.dependOn(&mod_test_run.step);

    ///////////////////////////////////////////////////////////////////////////
    // zig build fibonacci

    const fibonacci_step = b.step("fibonacci", "Run fibonacci benchmark");
    const fibonacci_exe = b.addExecutable(.{
        .name = "fibonacci-bench",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/fibonacci.zig"),
            .target = target,
            .optimize = .ReleaseFast,
            .imports = &.{
                .{
                    .name = "bench",
                    .module = mod,
                },
            },
        }),
    });
    const fibonacci_install = b.addInstallArtifact(fibonacci_exe, .{});
    const fibonacci_run = b.addRunArtifact(fibonacci_exe);
    fibonacci_step.dependOn(&fibonacci_install.step);
    fibonacci_step.dependOn(&fibonacci_run.step);
}
