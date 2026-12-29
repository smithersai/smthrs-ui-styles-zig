const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const lib = b.addModule("styles", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const components = b.dependency("smthrs_ui_css", .{ .target = target, .optimize = optimize });
    lib.addImport("components", components.module("components"));

    const tests = b.addTest(.{ .root_module = lib });
    b.step("test", "Run embedded stylesheet tests").dependOn(&b.addRunArtifact(tests).step);

    const exe = b.addExecutable(.{
        .name = "ui-styles",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "styles", .module = lib }},
        }),
    });
    b.installArtifact(exe);
}
