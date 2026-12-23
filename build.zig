const std = @import("std");

pub fn build(b: *std.Build) void {
    const zgpu = b.dependency("zgpu", .{});

    _ = b.addModule("pae", .{
        .root_source_file = b.path("src/root.zig"),
        .imports = &.{
            .{
                .name = "zgpu",
                .module = zgpu.module("root"),
            },
        },
    });
}
