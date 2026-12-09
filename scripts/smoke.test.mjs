import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdir, mkdtemp, readFile, realpath, rm, symlink } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { assertSmokeReport, macLoginKeychainPrepare, runApp } from "./smoke.mjs";

function report() {
  return {
    packaged: true, platform: "linux", arch: "arm64", welcomeVisible: true,
    screenshotWritten: true, hiddenMode: true, dockVisible: null,
    focusedWindow: false, analyticsEnabled: false, rendererHosted: false,
    windows: [{ visible: false, focused: false }],
  };
}

test("only a native packaged hidden welcome with analytics off passes", () => {
  assert.doesNotThrow(() => assertSmokeReport(report(), "linux", "arm64"));
  assert.doesNotThrow(() => assertSmokeReport({ ...report(), platform: "darwin", dockVisible: false }, "darwin", "arm64"));
  for (const invalid of [
    { packaged: false }, { platform: "darwin" }, { arch: "x64" },
    { welcomeVisible: false }, { screenshotWritten: false }, { hiddenMode: false },
    { dockVisible: true }, { focusedWindow: true }, { analyticsEnabled: true },
    { analyticsEnabled: null }, { rendererHosted: true }, { windows: [] },
    { windows: [{ visible: true, focused: false }] },
    { windows: [{ visible: false, focused: true }] },
  ]) assert.throws(() => assertSmokeReport({ ...report(), ...invalid }, "linux", "arm64"));
});

test("launcher retains output and records nonzero exits, timeouts, and inherited pipes", async () => {
  const root = await mkdtemp(join(tmpdir(), "happy-launch-test-"));
  try {
    const options = { cwd: root, env: process.env, logPath: join(root, "app.log"), timeout: 2000, drainTimeout: 100 };
    await runApp(process.execPath, ["-e", 'console.log("hello"); console.error("stderr")'], options);
    assert.match(await readFile(options.logPath, "utf8"), /hello/);
    assert.match(await readFile(options.logPath, "utf8"), /stderr/);
    await assert.rejects(runApp(process.execPath, ["-e", "process.exit(7)"], options), /exited 7/);
    assert.equal(JSON.parse(await readFile(`${options.logPath}.json`, "utf8")).code, 7);
    await assert.rejects(runApp(process.execPath, ["-e", 'console.log("before hang"); setInterval(() => {}, 1000)'], { ...options, timeout: 500 }), /timed out/);
    assert.match(await readFile(options.logPath, "utf8"), /before hang/);
    assert.equal(JSON.parse(await readFile(`${options.logPath}.json`, "utf8")).timedOut, true);
    // A live helper inherits stdout, but the main process exits successfully.
    await runApp(process.execPath, ["-e", 'require("node:child_process").spawn(process.execPath, ["-e", "setInterval(() => {}, 1000)"], { stdio: "inherit" }).unref()'], options);
    const lifecycle = JSON.parse(await readFile(`${options.logPath}.json`, "utf8"));
    assert.equal(lifecycle.code, 0);
    assert.equal(lifecycle.pipesClosed, undefined);
    await assert.rejects(runApp(join(root, "missing"), [], options), /ENOENT/);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test("an isolated macOS HOME gets its own unlocked login keychain", () => {
  const home = "/tmp/isolated-home";
  const keychain = `${home}/Library/Keychains/login.keychain-db`;
  const calls = [];
  let resolved = '    "/Users/runner/Library/Keychains/login.keychain-db"\n';
  const run = (file, args, options) => {
    calls.push({ file, args, home: options.env.HOME });
    if (args[0] === "default-keychain" && args.includes("-s")) resolved = `    "${keychain}"\n`;
    return args[0] === "default-keychain" ? resolved : "";
  };
  assert.equal(macLoginKeychainPrepare(home, run), keychain);
  assert.ok(calls.every((call) => call.file === "security" && call.home === home));
  assert.deepEqual(calls.map((call) => call.args), [
    ["create-keychain", "-p", "", keychain],
    ["unlock-keychain", "-p", "", keychain],
    ["set-keychain-settings", keychain],
    ["default-keychain", "-d", "user"],
    ["default-keychain", "-d", "user", "-s", keychain],
    ["default-keychain", "-d", "user"],
  ]);
  assert.throws(() => macLoginKeychainPrepare(home, () => '"/elsewhere.keychain-db"'), /resolves \/elsewhere\.keychain-db/);
});

// macOS's temporary folders sit behind a symlink (/var is /private/var), and
// the Keychain answers with the real path.
test("a keychain named by its real path is the isolated HOME's own", async () => {
  const root = await mkdtemp(join(tmpdir(), "happy-keychain-link-"));
  try {
    await mkdir(join(root, "private", "home", "Library", "Keychains"), { recursive: true });
    await symlink(join(root, "private"), join(root, "var"));
    const home = join(root, "var", "home");
    const answer = `"${join(await realpath(root), "private", "home", "Library", "Keychains", "login.keychain-db")}"`;
    const calls = [];
    const run = (_file, args) => { calls.push(args[0]); return args[0] === "default-keychain" ? answer : ""; };
    assert.equal(macLoginKeychainPrepare(home, run), join(home, "Library", "Keychains", "login.keychain-db"));
    assert.equal(calls.filter((call) => call === "default-keychain").length, 2);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// What the app's safeStorage does before its first window: find or add a
// generic password in the default keychain, which `~` resolves from HOME.
test("the app's keychain key can be kept under the isolated HOME", { skip: process.platform !== "darwin" }, async () => {
  const home = await mkdtemp(join(tmpdir(), "happy-keychain-test-"));
  const security = (...args) => execFileSync("security", args, {
    env: { ...process.env, HOME: home }, encoding: "utf8", timeout: 10_000, stdio: ["ignore", "pipe", "pipe"],
  });
  const add = () => security("add-generic-password", "-s", "Happy Safe Storage", "-a", "Happy", "-w", "smoke");
  try {
    // Without its own keychain the add fails or waits on a prompt.
    assert.throws(add);
    const keychain = macLoginKeychainPrepare(home);
    add();
    assert.ok(security("find-generic-password", "-s", "Happy Safe Storage", "-a", "Happy").includes(await realpath(keychain)));
  } finally {
    try { execFileSync("security", ["delete-keychain", join(home, "Library", "Keychains", "login.keychain-db")], { env: { ...process.env, HOME: home }, stdio: "ignore" }); } catch {}
    await rm(home, { recursive: true, force: true });
  }
});
