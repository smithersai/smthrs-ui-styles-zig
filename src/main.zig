//! Write exactly one stylesheet or the component ID map to standard output.
const std = @import("std");
const styles = @import("styles");
const Output = enum { components, themed, primitives, frame, xterm, ids };

fn usage() u8 {
    std.debug.print("Usage: ui-styles gui|smithers components|themed|primitives|frame|xterm|ids\n", .{});
    return 2;
}

pub fn main(init: std.process.Init) !u8 {
    const a = init.arena.allocator();
    const args = try init.minimal.args.toSlice(a);
    if (args.len != 3) return usage();
    const producer = std.meta.stringToEnum(styles.Producer, args[1]) orelse return usage();
    const mode = std.meta.stringToEnum(Output, args[2]) orelse return usage();
    const text = switch (mode) {
        .components, .themed => try styles.compose(a, producer, .{ .with_theme = mode == .themed }),
        .primitives => styles.primitiveCss(producer),
        .frame => styles.frameBaseCss(producer),
        .xterm => styles.xtermBaseCss(producer),
        .ids => ids: {
            var object: std.json.Value = .{ .object = .empty };
            for (styles.id_names, styles.ids) |name, value| {
                try object.object.put(a, name, .{ .string = value });
            }
            break :ids try std.json.Stringify.valueAlloc(a, object, .{});
        },
    };
    try std.Io.File.stdout().writeStreamingAll(init.io, text);
    return 0;
}
