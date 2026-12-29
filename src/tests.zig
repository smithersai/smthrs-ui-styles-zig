const std = @import("std");
const styles = @import("root.zig");
const css = @import("components");
const t = std.testing;
const producers = [_]styles.Producer{ .gui, .smithers };

test "all component slots have nonempty, trusted input" {
    try t.expectEqual(@as(usize, 72), styles.template_count);
    for (producers) |producer| {
        const inputs = try styles.blocks(producer);
        for (inputs.items) |text| {
            try t.expect(text != null and text.?.len > 0);
            try t.expect(std.unicode.utf8ValidateSlice(text.?));
        }
    }
}

test "default sheets match upstream sizes, include the motion policy and have no open slots" {
    for (producers, [_]usize{ 272317, 278140 }) |producer, len| {
        const sheet = try styles.compose(t.allocator, producer, .{});
        defer t.allocator.free(sheet);
        try t.expectEqual(len, sheet.len);
        try t.expect(std.mem.find(u8, sheet, "${t.") == null);
        try t.expect(std.mem.find(u8, sheet, css.token(producer, .primary)) != null);
        const motion = try css.uiCss(t.allocator, producer, &.{}, false);
        defer t.allocator.free(motion);
        try t.expect(motion.len > 0);
        try t.expect(std.mem.endsWith(u8, sheet, motion));
    }
}

test "themed sheets prepend the matching host primitives" {
    for (producers, [_]usize{ 286936, 292734 }) |producer, len| {
        const full = try styles.compose(t.allocator, producer, .{ .with_theme = true });
        defer t.allocator.free(full);
        try t.expectEqual(len, full.len);
        const plain = try styles.compose(t.allocator, producer, .{});
        defer t.allocator.free(plain);
        try t.expect(std.mem.endsWith(u8, full, plain));
        const prefix = full[0 .. full.len - plain.len];
        try t.expectEqual(@as(u8, '\n'), prefix[prefix.len - 1]);
        try t.expect(std.mem.endsWith(u8, prefix[0 .. prefix.len - 1], styles.primitiveCss(producer)));
        const other: styles.Producer = if (producer == .gui) .smithers else .gui;
        try t.expect(!std.mem.eql(u8, styles.primitiveCss(producer), styles.primitiveCss(other)));
    }
}

test "host rules stay literal and follow the complete sheet" {
    const suffix = "\r\n.pay { --literal: '${t.primary}'; }  \n";
    const full = try styles.compose(t.allocator, .gui, .{ .extra = suffix });
    defer t.allocator.free(full);
    const plain = try styles.compose(t.allocator, .gui, .{});
    defer t.allocator.free(plain);
    try t.expectEqualStrings(plain, full[0..plain.len]);
    try t.expectEqualStrings("\n" ++ suffix, full[plain.len..]);
}

test "frame and terminal assets preserve the vendor notice" {
    for (producers) |producer| {
        const frame = styles.frameBaseCss(producer);
        const terminal = styles.xtermBaseCss(producer);
        try t.expect(std.mem.startsWith(u8, frame, "html,body{"));
        try t.expect(std.mem.find(u8, frame, "overflow:hidden") != null);
        try t.expect(std.mem.find(u8, terminal, "The xterm.js authors") != null);
        try t.expect(std.mem.find(u8, terminal, "Permission is hereby granted") != null);
        try t.expect(std.mem.find(u8, terminal, ".xterm") != null);
    }
}

test "IDs are unique and the host marker is stable" {
    try t.expectEqual(@as(usize, 12), styles.ids.len);
    try t.expectEqualStrings("data-smithers-ui", styles.style_attribute);
    var found: usize = 0;
    for (styles.id_names, styles.ids, 0..) |name, value, i| {
        try t.expect(std.mem.endsWith(u8, name, "_CSS_ID"));
        for (styles.ids[0..i]) |earlier| try t.expect(!std.mem.eql(u8, value, earlier));
        if (std.mem.eql(u8, name, "VAULT_CSS_ID")) {
            try t.expectEqualStrings("vault", value);
            found += 1;
        }
        if (std.mem.eql(u8, name, "CALENDAR_CSS_ID")) {
            try t.expectEqualStrings("calendar", value);
            found += 1;
        }
    }
    try t.expectEqual(@as(usize, 2), found);
}

test "invalid and overlong additions fail without returning partial CSS" {
    try t.expectError(error.InvalidUtf8, styles.compose(t.allocator, .gui, .{ .extra = "\xff" }));
    const too_long = try t.allocator.alloc(u8, css.max_bytes);
    defer t.allocator.free(too_long);
    @memset(too_long, 'x');
    try t.expectError(error.TooLarge, styles.compose(t.allocator, .smithers, .{ .extra = too_long }));
    const retry = try styles.compose(t.allocator, .smithers, .{});
    defer t.allocator.free(retry);
    try t.expectEqual(@as(usize, 278140), retry.len);
}

fn allocate(a: std.mem.Allocator) !void {
    const full = try styles.compose(a, .gui, .{ .with_theme = true, .extra = "p{}" });
    defer a.free(full);
    try t.expect(std.mem.endsWith(u8, full, "\np{}"));
}

test "all allocation failure paths release the partial sheet" {
    try t.checkAllAllocationFailures(t.allocator, allocate, .{});
}
