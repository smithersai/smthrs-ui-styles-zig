//! The canonical GUI and Smithers sheets from embedded component sources.
//! Only the returned assembled sheets need to be freed.
const std = @import("std");
const css = @import("components");
const assets = @import("assets.zig");

pub const Producer = css.Producer;
pub const Block = css.Block;
pub const Error = css.Error;
pub const id_names = assets.id_names;
pub const ids = assets.ids;
pub const style_attribute = css.style_attribute;
pub const template_count = assets.names.len;

comptime {
    @setEvalBranchQuota(5000);
    if (template_count + 1 != css.order.len or !std.mem.eql(u8, css.order[template_count], "reducedMotionCss"))
        @compileError("Check the component inventory and reserved motion policy");
    for (assets.names, css.order[0..template_count]) |name, expected| {
        if (!std.mem.eql(u8, name, expected)) @compileError("Component order changed at " ++ name);
    }
}

fn source(producer: Producer) *const assets.Set {
    return switch (producer) {
        .gui => &assets.gui,
        .smithers => &assets.smithers,
    };
}

/// Borrow the host's frame rules for generated views.
pub fn frameBaseCss(producer: Producer) []const u8 {
    return source(producer).frame_base_css;
}

/// Borrow the xterm base rules including their original license notice.
pub fn xtermBaseCss(producer: Producer) []const u8 {
    return source(producer).xterm_base_css;
}

/// Borrow the host rules that follow the theme when with_theme is true.
pub fn primitiveCss(producer: Producer) []const u8 {
    return source(producer).primitive_css;
}

/// Return the 72 trusted templates. The slices point to static storage.
/// Apply token interpolation when sending them to the component library.
pub fn blocks(producer: Producer) Error!css.Blocks {
    var result: css.Blocks = .{};
    const keys = std.enums.values(Block);
    for (keys[0..template_count], source(producer).templates) |key, text| {
        try result.put(key, text);
    }
    return result;
}

pub const Options = struct {
    with_theme: bool = false,
    extra: []const u8 = "",
};

/// Build a complete stylesheet. Free the result with the allocator passed
/// here. Any extra CSS must be trusted and is appended literally.
pub fn compose(a: std.mem.Allocator, producer: Producer, options: Options) Error![]u8 {
    const input = try blocks(producer);
    return css.composeSmithersUiStyles(a, producer, &input, .{
        .primitive_css = if (options.with_theme) primitiveCss(producer) else null,
        .extra = options.extra,
        .interpolate = true,
    });
}

test {
    _ = @import("tests.zig");
}
