# Complete Smithers stylesheets in Zig

Generate CSS for [GUI Workbench](https://github.com/smithersai/gui/tree/35af53c3b97d54ff756e1cf6516b92172131112a/web/packages/smithers/ui)
or [Smithers MVP](https://github.com/smithersai/smithers/tree/ca6cf196374c4f0c77f6b3fdceff5bbbce9f6844/packages/smithers/ui).
Pick the producer that supplies your components. Its colors, fonts and
layout rules travel together. The library embeds all 72 component
templates per producer and uses the [component package](https://github.com/smithersai/smthrs-ui-css-zig)
to resolve tokens and append the reduced-motion rules.

## Try the command

Start in an empty directory on x86-64 Linux with Git, Bash and Zig
0.17.1. The first build fetches pinned Zig dependencies. Running the
executable requires neither Node nor the original TypeScript sources.

```bash
git clone https://github.com/smithersai/smthrs-ui-styles-zig.git
cd smthrs-ui-styles-zig
zig build
tool=./zig-out/bin/ui-styles
"$tool" gui components > zig-out/gui.css
wc -c < zig-out/gui.css
```

Expect exit 0 and a count of `272317` bytes. The command writes exactly
the selected bytes, with no extra line break. Try `"$tool" gui unknown`.
Expect exit 2, empty standard output and this diagnostic on standard error.

```text
Usage: ui-styles gui|smithers components|themed|primitives|frame|xterm|ids
```

Run `"$tool" smithers themed | wc -c` to check recovery. Expect `292734`.

| Output | GUI bytes | Smithers bytes | When to use it |
|---|---:|---:|---|
| `components` | 272317 | 278140 | The host already sets its theme and base styles. |
| `themed` | 286936 | 292734 | Prepend the theme and primitive rules for a standalone view. |
| `primitives` | 9606 | 9565 | The host installs its own theme separately. |
| `frame` | 115 | 115 | Set viewport defaults for a full frame. |
| `xterm` | 7112 | 7112 | Load the terminal base before the host's terminal overrides. |

Use `ids` for a JSON object containing 12 component style identifiers.
Keep the host's installation order, extra rules, CSP handling and DOM
updates. Check a 320-pixel viewport and a narrow sidebar. The calendar
control groups should wrap without hiding any of the six buttons.
Tab through the views. The selected view should show a focus ring too.

## Import the library

From the checkout, create a sibling consumer.

```bash
cd ..
mkdir styles_consumer
cd styles_consumer
zig init
```

Add this entry to `.dependencies` in `build.zig.zon`.

```zig
.smthrs_ui_styles = .{ .path = "../smthrs-ui-styles-zig" },
```

Immediately after the `exe` declaration in `build.zig`, add the import.

```zig
const dep = b.dependency("smthrs_ui_styles", .{
    .target = target,
    .optimize = optimize,
});
exe.root_module.addImport("styles", dep.module("styles"));
```

Replace the consumer's `src/main.zig` with this program.

```zig
const std = @import("std");
const styles = @import("styles");

pub fn main() !void {
    const a = std.heap.page_allocator;
    const sheet = try styles.compose(a, .gui, .{});
    defer a.free(sheet);
    std.debug.print("{d}\n", .{sheet.len});
}
```

Run `zig build run` and expect `272317` on standard error. Change
`.gui` to `.smithers` and expect `278140`. Restore `.gui` and verify
`272317` again. Return with `cd ../smthrs-ui-styles-zig` and remove
only the scratch consumer `../styles_consumer`.

## Choose the assembly boundary

- `compose` allocates the final sheet. Free it with the same allocator.
  Set `.with_theme = true` to prepend the matching theme and primitives.
  A nonempty `.extra` follows a newline. Only pass trusted CSS. The
  library validates UTF-8 and limits the final result to 1 MiB. It
  preserves extra rules literally and performs no CSS sanitization.
- `primitiveCss`, `frameBaseCss` and `xtermBaseCss` borrow static bytes.
  `id_names` and `ids` share the same order. The host marker is
  `style_attribute`, whose value is `data-smithers-ui`.
- `blocks` returns the template set by value. Its contents borrow static
  storage and still contain token markers. Use the component package's
  interpolation mode if composing these by hand.

For an existing app, compare the candidate with the installed sheet
before replacing it. To roll back, restore the previous stylesheet
provider and its matching dependency pins together.

## Verify a change

Use Node 24.22.2, Bash, curl, sha256sum, sed and diff for reference checks.
Start in the library checkout.

```bash
zig fmt --check build.zig build.zig.zon src tests tools
zig build
zig build test --summary all
zig build test -Doptimize=ReleaseSafe --summary all
bash tools/rebuild.sh --check
bash tests/compare.sh
```

Expect nine tests per native mode, identical generated files, 34 CSS
and identifier comparisons and five rejected command lines. CI repeats
the CLI comparison with Node 26.15.1.

[The reference manifest](tests/fetch.sh) pins source files by revision
and SHA-256. [The generator](tools/generate.mjs) checks each template
against its original export. After reviewing both upstream revisions
and their hashes, run `bash tools/rebuild.sh` without `--check` to
replace `src/assets` and `src/assets.zig`. Inspect the diff, verify
license notices and repeat all checks. Keep those generated files under
version control. Clean disposable files with
`rm -rf zig-out .zig-cache zig-pkg tests/reference`.

See the [change log](CHANGELOG.md) and [MIT license](LICENSE).
The terminal sheet retains its upstream xterm.js MIT notice.
