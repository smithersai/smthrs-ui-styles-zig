import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";

const cli = process.argv[2];
assert.ok(cli, "supply the ui-styles executable");
const digest = bytes => createHash("sha256").update(bytes).digest("hex");

function request(args, expectedExit = 0) {
  const { status, stdout, stderr, error } = spawnSync(cli, args, { maxBuffer: 2 ** 21 });
  if (error) throw error;
  assert.equal(status, expectedExit, stderr.toString());
  if (expectedExit === 0) assert.equal(stderr.length, 0);
  else {
    assert.equal(stdout.length, 0);
    assert.match(stderr.toString(), /^Usage: ui-styles/);
  }
  return stdout;
}

let checks = 0;
for (const producer of ["gui", "smithers"]) {
  const base = "./reference/" + producer;
  const ui = await import(base + "/ui-css/src/index.ts");
  const guide = await import(base + "/ui-styleguide/src/index.ts");
  const { composeSmithersUiStyles: compose } = await import(base + "/compose.ts");
  assert.equal(compose(), ui.uiCss);
  assert.equal(ui.smithersUiCss(), ui.uiCss);
  const sheets = {
    components: ui.uiCss,
    themed: compose({ withTheme: true }),
    primitives: guide.workflowUiPrimitiveCss,
    frame: ui.frameBaseCss,
    xterm: ui.xtermBaseCss,
  };
  for (const [name, reference] of Object.entries(sheets)) {
    assert.equal(typeof reference, "string", name);
    const want = Buffer.from(reference);
    const actual = request([producer, name]);
    assert.ok(actual.equals(want), producer + "/" + name +
      " expected " + digest(want) + ", received " + digest(actual));
    console.log(producer, name, actual.length, digest(actual));
    checks++;
  }
  const keys = Object.keys(ui).filter(key => key.endsWith("_CSS_ID")).sort();
  assert.equal(keys.length, 12);
  const ids = JSON.parse(request([producer, "ids"]));
  assert.deepEqual(Object.keys(ids), keys);
  for (const key of keys) {
    assert.equal(ids[key], ui[key], key);
    checks++;
  }
}
for (const args of [[], ["gui"], ["other", "components"], ["gui", "unknown"], ["smithers", "ids", "extra"]]) {
  request(args, 2);
}
assert.equal(checks, 34);
console.log("PASS 34 CSS and identifier comparisons and 5 usage errors");
