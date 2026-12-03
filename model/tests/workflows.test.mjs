// The gate's shape (SO-demo P0·S0.1 T2–T3, contracts §2, D-28; review-121) — the parts a later edit could quietly
// undo: the job name master's protection requires, the ttr-core ref coming only from toolchain.lock, the toolchain
// cache keyed by the commit, the Kotlin loader built at veles's version and run exactly when the lock says so.
// Static: parses the YAML, runs nothing. Run: node --test model/tests/workflows.test.mjs.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

// js-yaml borrowed from the sibling tatrman checkout, as model/queries/tests/queries.test.mjs does.
const tatrmanPackages = process.env.TATRMAN_PACKAGES ?? path.resolve(root, '../tatrman/packages');
const yaml = await import(
  path.resolve(tatrmanPackages, '../node_modules/.pnpm/js-yaml@4.1.1/node_modules/js-yaml/dist/js-yaml.mjs')
);

const readText = (rel) => readFile(path.join(root, rel), 'utf-8');
const justfileText = await readText('justfile');
const gateText = await readText('.github/workflows/model-gate.yml');
const actionText = await readText('.github/actions/toolchain/action.yml');
const regenText = await readText('.github/workflows/regenerate.yml');
const gate = yaml.load(gateText);
const action = yaml.load(actionText);
const regen = yaml.load(regenText);
const managed = yaml.load(await readText('.github/workflows/regenerate-managed.yml'));
const gateSteps = gate.jobs['model-gate'].steps;
const actionSteps = action.runs.steps;
const regenJob = regen.jobs.regenerate;
const regenSteps = regenJob.steps;

test('W1 — the job is still `model-gate`: the required status check on master (#85) is that name', () => {
  assert.deepEqual(Object.keys(gate.jobs), ['model-gate']);
});

test('W2 — exactly three ttr-core checkouts, all in the action: model, serving loader and recipe compiler pins', () => {
  const uses = gateSteps.filter((s) => s.uses === './hartland/.github/actions/toolchain');
  assert.equal(uses.length, 1);
  for (const [name, steps] of [['model-gate.yml', gateSteps], ['regenerate.yml', regenSteps]]) {
    assert.deepEqual(steps.filter((s) => s.with?.repository === 'Collite/ttr-core'), [],
      `${name}: a ttr-core checkout of its own bypasses toolchain.lock`);
    assert.ok(!steps.some((s) => /gradlew|pnpm install/.test(s.run ?? '')), `${name}: a toolchain build of its own`);
  }
  const checkouts = actionSteps.filter((s) => s.with?.repository === 'Collite/ttr-core').map((s) => [s.with.path, s.with.ref]);
  assert.deepEqual(checkouts, [
    ['tatrman', '${{ env.TTR_CORE_REF }}'],
    ['ttr-loader', 'grammar/v${{ env.VELES_TTR_METADATA }}'],
    ['ttrp', '${{ env.TTRP_REF }}'],
  ]);
});

test('W3 — the ttr-core ref comes from toolchain.lock and is written nowhere else', () => {
  const read = actionSteps.findIndex((s) => /scripts\/toolchain-lock\.py/.test(s.run ?? ''));
  const checkout = actionSteps.findIndex((s) => s.with?.repository === 'Collite/ttr-core');
  assert.ok(read >= 0 && checkout > read, 'the lock is read before the checkout');
  assert.match(actionSteps[read].run, /GITHUB_ENV/);
  assert.equal(actionSteps[checkout].with.ref, '${{ env.TTR_CORE_REF }}');
  for (const [name, text] of [['model-gate.yml', gateText], ['action.yml', actionText], ['regenerate.yml', regenText]]) {
    const code = text.split('\n').filter((l) => !/^\s*#/.test(l)).join('\n');
    assert.doesNotMatch(code, /grammar\/v\d/, `${name}: a grammar ref outside toolchain.lock`);
  }
});

test('W4 — the caches: keyed by the commit (a re-cut tag misses), one path list, builds only on a miss', () => {
  const restores = actionSteps.filter((s) => s.uses?.startsWith('actions/cache/restore@'));
  const saves = actionSteps.filter((s) => s.uses?.startsWith('actions/cache/save@'));
  assert.equal(restores.length, 3);
  assert.equal(saves.length, 3);
  const [restore, loaderRestore] = [restores.find((s) => s.id === 'restore'), restores.find((s) => s.id === 'loader-restore')];
  assert.ok(restore && loaderRestore);
  assert.match(restore.with.key, /\$\{\{ env\.TTR_CORE_SHA \}\}/);
  assert.match(loaderRestore.with.key, /\$\{\{ env\.TTR_LOADER_SHA \}\}/);
  for (const [sha, dir] of [['TTR_CORE_SHA', 'tatrman'], ['TTR_LOADER_SHA', 'ttr-loader'], ['TTRP_SHA', 'ttrp']]) {
    const writes = actionSteps.findIndex((s) => new RegExp(`${sha}="?\\$\\(git -C ${dir} rev-parse HEAD\\)`).test(s.run ?? ''));
    const checkout = actionSteps.findIndex((s) => s.with?.repository === 'Collite/ttr-core' && s.with.path === dir);
    assert.ok(checkout >= 0 && writes > checkout, `${sha} is written after the ${dir} checkout`);
  }
  // The toolchain's path list lives once, in the env; restore and save both read it.
  for (const s of [restore, saves.find((s) => s.with.key === '${{ steps.restore.outputs.cache-primary-key }}')]) {
    assert.equal(s.with.path, '${{ env.TOOLCHAIN_CACHE_PATHS }}');
  }
  const list = actionSteps.find((s) => /TOOLCHAIN_CACHE_PATHS<<EOF/.test(s.run ?? ''));
  for (const want of ['tatrman/node_modules', 'tatrman/packages/*/node_modules', 'tatrman/packages/*/dist',
    'tatrman/packages/kotlin/*/build/install']) {
    assert.ok(list.run.split('\n').some((l) => l.includes(`'${want}'`)), `cached: ${want}`);
  }
  assert.equal(saves.find((s) => s.with.key === '${{ steps.loader-restore.outputs.cache-primary-key }}')?.with.path,
    loaderRestore.with.path);
  const builds = actionSteps.filter((s) => /gradlew|pnpm install/.test(s.run ?? ''));
  assert.ok(builds.length >= 3);
  for (const s of builds) assert.match(s.if ?? '', /cache-hit != 'true'/, `${s.name}: builds on a hit`);
  assert.ok(!('outputs' in action), 'no cache-hit output: nothing reads it');
});

test('W5 — the Kotlin loader: veles\'s version, stamped, run exactly when the lock says strict-load', () => {
  // Every Gradle line that names the loader stamps the version and builds in ttr-loader/, never in tatrman/.
  const loaderBuilds = actionSteps.filter((s) => /ttr-metadata-cli/.test(s.run ?? ''));
  assert.equal(loaderBuilds.length, 1);
  for (const s of loaderBuilds) {
    assert.match(s.run, /-Pversion="\$VELES_TTR_METADATA"/);
    assert.match(s.run, /--no-configuration-cache/);
    assert.equal(s['working-directory'], 'ttr-loader');
  }
  const recipe = justfileText.split('\nbuild-loader')[1]?.split('\n\n')[0] ?? '';
  assert.match(recipe, /ttr-metadata-cli:installDist/, 'justfile: build-loader builds the loader');
  assert.match(recipe, /-Pversion="\$VELES_TTR_METADATA"/, 'justfile: build-loader stamps the version');
  // Every loader step in the action runs only when asked for AND the lock turns the strict load on.
  const isLoaderStep = (s) => /ttr-loader|TTR_LOADER_SHA|loader-restore/.test(JSON.stringify({ ...s, if: undefined }));
  const loaderSteps = actionSteps.filter(isLoaderStep);
  assert.equal(loaderSteps.length, 5, 'checkout, commit, restore, build, save');
  for (const s of loaderSteps) {
    assert.match(s.if ?? '', /inputs\.with-loader == 'true' && env\.STRICT_LOAD == 'true'/, `${s.name ?? s.uses}`);
  }
  assert.equal(gateSteps.find((s) => s.uses === './hartland/.github/actions/toolchain').with?.['with-loader'], 'true');
  assert.notEqual(regenSteps.find((s) => s.uses === './hartland/.github/actions/toolchain').with?.['with-loader'], 'true',
    'regenerate never pays for the loader');

  const lexicon = gateSteps.findIndex((s) => s.run === 'just check-lexicon');
  const load = gateSteps.findIndex((s) => s.name === 'load with the Kotlin loader');
  assert.ok(lexicon >= 0 && load > lexicon);
  const step = gateSteps[load];
  assert.equal(step.if, "env.STRICT_LOAD == 'true'", 'no other guard: a missing CLI must fail the load');
  assert.match(step.run, /^just load-model\b/);
  // `| tee` under the runner's default `bash -e` (no pipefail) would turn a red load green.
  assert.equal(step.shell, 'bash');
  const notice = gateSteps.find((s) => s.if === "env.STRICT_LOAD != 'true'");
  assert.match(notice?.run ?? '', /::notice title=strict load off::/);
  for (const [name, text] of [['model-gate.yml', gateText], ['action.yml', actionText], ['regenerate.yml', regenText]]) {
    const ifs = [...text.matchAll(/^\s*if:(.*)$/gm)].map((m) => m[1]);
    assert.ok(!ifs.some((c) => /build\/install/.test(c)), `${name}: a step guarded on what a build happened to produce`);
  }
});

// ── regenerate.yml (SO-demo P0·S0.2 T3, contracts §1, D-21) ──────────────────────────────────────────────────────

test('G1 — triggered by the BFF\'s dispatch and by a pull request touching what generated/ is built from', () => {
  assert.ok('workflow_dispatch' in regen.on);
  // agents/: an agent's scope is what the Golem's layouts (model/layouts/agent/, built beside generated/) list.
  for (const p of ['model/**', 'automation/**', 'agents/**', 'modeler.toml', 'lexicon/**', 'toolchain.lock']) {
    assert.ok(regen.on.pull_request.paths.includes(p), p);
  }
  assert.deepEqual(regen.permissions, { contents: 'read' }, 'GITHUB_TOKEN stays read-only: the push is the App\'s');
});

test('G2 — the job runs on Studio branches and same-repo pull requests only', () => {
  assert.match(regenJob.if, /startsWith\(github\.ref_name, 'model\/'\)/);
  assert.match(regenJob.if, /startsWith\(github\.ref_name, 'demo\/'\)/);
  assert.match(regenJob.if, /github\.event\.pull_request\.head\.repo\.full_name == github\.repository/);
  assert.match(regenJob.if, /!startsWith\(github\.head_ref \|\| github\.ref_name, 'model\/bpdsk-'\)/);
});

test('managed dispatch builds without the updater and publishes only from the master workflow', () => {
  assert.deepEqual(Object.keys(managed.on), ['workflow_dispatch']);
  assert.deepEqual(Object.keys(managed.on.workflow_dispatch.inputs), ['target_ref', 'expected_head', 'request_id']);
  assert.deepEqual(managed.permissions, { contents: 'read' });
  const { build, publish } = managed.jobs;
  for (const job of [build, publish]) {
    assert.match(job.if, /github\.ref == 'refs\/heads\/master'/);
    const checkout = job.steps.find(step => step.uses?.startsWith('actions/checkout@'));
    assert.equal(checkout.with.ref, '${{ github.workflow_sha }}');
    assert.equal(checkout.with['persist-credentials'], false);
  }
  assert.ok(!build.environment && !JSON.stringify(build).includes('secrets.'));
  assert.equal(publish.needs, 'build');
  assert.equal(publish.environment, 'studio-managed-regeneration');
  const validate = publish.steps.findIndex(step => step.id === 'change');
  const mint = publish.steps.findIndex(step => step.id === 'updater');
  assert.ok(validate >= 0 && mint > validate);
  assert.equal(publish.steps[mint].if, "steps.change.outputs.changed == 'true'");
  assert.equal(publish.steps[mint].with['permission-contents'], 'write');
  assert.equal(publish.steps.at(-1).with.name, 'studio-regeneration-receipt');
});

test('G3 — the App token: minted after the build, only when stale and the secret is set; no credentials persisted', () => {
  assert.equal(regenJob.env.STUDIO_APP_ID, '${{ secrets.STUDIO_APP_ID }}', 'a step `if:` cannot read secrets — the job env can');
  const checkout = regenSteps.find((s) => s.uses?.startsWith('actions/checkout@'));
  assert.equal(checkout.with['persist-credentials'], false, 'no token in .git/config while the toolchain builds');
  assert.ok(!('token' in checkout.with), 'checked out with the default token');
  assert.equal(checkout.with.ref, '${{ env.BRANCH }}', 'the branch head, not a PR merge commit');
  const mint = regenSteps.findIndex((s) => s.uses?.startsWith('actions/create-github-app-token@'));
  const regenAt = regenSteps.findIndex((s) => s.id === 'regen');
  const toolchainAt = regenSteps.findIndex((s) => s.uses === './hartland/.github/actions/toolchain');
  assert.ok(toolchainAt < regenAt && regenAt < mint, 'the token is minted after the build');
  assert.equal(regenSteps[mint].if, "steps.regen.outputs.stale == 'true' && env.STUDIO_APP_ID != ''");
});

test('G4 — the job runs the local dry-run script itself, its exit code read with -e off; a depth-1 checkout', () => {
  assert.ok(regenSteps.some((s) => s.uses === './hartland/.github/actions/toolchain'));
  const step = regenSteps.find((s) => s.id === 'regen');
  assert.ok(step);
  const lines = step.run.split('\n').map((l) => l.trim());
  const call = lines.findIndex((l) => /regenerate-local\.sh/.test(l));
  assert.ok(lines.slice(0, call).includes('set +e'), '`run:` is bash -e: exit 10 would end the step');
  assert.match(step.run, /10\)\s*echo "stale=true"/);
  assert.match(step.run, /0\)\s*echo "stale=false"/);
  const checkout = regenSteps.find((s) => s.uses?.startsWith('actions/checkout@'));
  assert.ok(!('fetch-depth' in checkout.with), 'the branch checkout needs the head only');
  const detect = regenSteps.find((s) => s.id === 'recipes');
  const toolchain = regenSteps.find((s) => s.uses === './hartland/.github/actions/toolchain');
  assert.ok(regenSteps.indexOf(detect) < regenSteps.indexOf(toolchain));
  assert.match(detect.run, /git fetch --no-tags --depth=1 origin refs\/heads\/master:refs\/remotes\/origin\/master/);
  assert.match(detect.run, /needed="\$\(bash scripts\/regenerate-local\.sh --recipes-needed\)" \|\| needed=true/,
    'a branch cut before the recipe probe can still run regeneration');
  assert.equal(toolchain.with['with-recipes'], '${{ steps.recipes.outputs.needed }}');
});

test('G5 — the push: scripts/regenerate-push.sh, only when stale with a token; stale without one fails a dispatch', async () => {
  const push = regenSteps.find((s) => /regenerate-push\.sh/.test(s.run ?? ''));
  assert.match(push.if, /steps\.regen\.outputs\.stale == 'true'/);
  assert.match(push.if, /steps\.app-token\.outputs\.token != ''/);
  assert.match(push.run, /bash scripts\/regenerate-push\.sh "\$BRANCH"/);
  assert.match(push.run, /BOT_EMAIL="\$\{bot_id\}\+\$\{APP_SLUG\}\[bot\]@users\.noreply\.github\.com"/);
  assert.ok(!/\$\{\{/.test(push.run), 'no ${{ }} inside run: — a branch name reaches the shell only through env');
  assert.ok(!regenSteps.some((s) => /git (push|commit|add)/.test(s.run ?? '')), 'the workflow commits through the script only');
  // The script stages just the derived paths, with the agreed commit message.
  const script = await readText('scripts/regenerate-push.sh');
  assert.match(script, /local built=\(generated model\/layouts\/agent\)/);
  assert.match(script, /bash scripts\/regenerate-local\.sh --derived-recipe-paths/);
  assert.deepEqual([...script.matchAll(/git add ([^\n]+)/g)].map((m) => m[1].trim()), ['-A -- "${present[@]}"']);
  assert.match(script, /commit -q -m "regenerate: derived artifacts for \$\(git rev-parse --short HEAD\)"/);
  // Stale and no token: a dispatch exits non-zero, a pull request warns.
  const skips = regenSteps.filter((s) => /steps\.app-token\.outputs\.token == ''/.test(s.if ?? ''));
  const onDispatch = skips.find((s) => /github\.event_name == 'workflow_dispatch'/.test(s.if));
  const onPr = skips.find((s) => /github\.event_name != 'workflow_dispatch'/.test(s.if));
  assert.ok(onDispatch && onPr);
  assert.match(onDispatch.run, /::error /);
  assert.match(onDispatch.run, /exit 1/);
  assert.match(onPr.run, /::warning /);
  assert.doesNotMatch(onPr.run, /exit [1-9]/);
});

test('G7 — pull requests cover model regeneration inputs and reader fixtures', async () => {
  const paths = regen.on.pull_request.paths;
  assert.ok(paths.includes('automation/**'), 'resolved-packages.json is built from automation/ too');
  const manifest = await readText('modeler.toml');
  const roots = JSON.parse(manifest.match(/^extra-model-roots\s*=\s*(\[[^\]]*\])/m)[1]);
  for (const r of roots) assert.ok(paths.includes(`${r}/**`), `[ttrp].extra-model-roots names ${r}, the paths do not`);
  const prefixes = paths.filter((p) => p.endsWith('/**')).map((p) => p.slice(0, -2));
  // sources/ holds reader fixtures and goldens. Its own workflow runs on every pull request.
  const readerEvents = yaml.load(await readText('.github/workflows/readers.yml')).on;
  assert.ok(Object.hasOwn(readerEvents, 'pull_request'), 'reader fixtures need pull_request CI');
  assert.equal(readerEvents.pull_request?.paths, undefined, 'reader CI must cover fixture paths');
  assert.equal(readerEvents.pull_request?.['paths-ignore'], undefined, 'reader CI must cover fixture paths');
  const sources = (await readdir(root, { recursive: true }))
    .filter((f) => /\.ttr[a-z]*$/.test(f) && !f.split(path.sep).some((d) => d === '.git' || d === 'node_modules' || d === '.modeler'))
    .map((f) => f.split(path.sep).join('/'))
    .filter((f) => !f.startsWith('sources/'));
  assert.ok(sources.length > 0);
  const uncovered = sources.filter((f) => !prefixes.some((p) => f.startsWith(p)));
  assert.deepEqual(uncovered, [], 'TTR sources outside every pull_request path');
});

test('G6 — concurrency per event and branch: a pull request run never cancels a dispatched one', () => {
  assert.equal(regen.concurrency.group, 'regenerate-${{ github.event_name }}-${{ github.head_ref || github.ref_name }}');
  assert.equal(regen.concurrency['cancel-in-progress'], "${{ github.event_name == 'pull_request' }}");
});

test('recipe toolchain is opt-in, pinned, stamped and cached per commit', () => {
  assert.equal(gateSteps.find(s => s.uses === './hartland/.github/actions/toolchain').with['with-recipes'], 'true');
  assert.notEqual(regenSteps.find(s => s.uses === './hartland/.github/actions/toolchain').with?.['with-recipes'], 'true');
  const restore = actionSteps.find(s => s.id === 'ttrp-restore');
  assert.match(restore.with.key, /env\.TTRP_SHA/);
  assert.match(restore.with.key, /env\.TTRP_VERSION/);
  const builds = actionSteps.filter(s => /ttrp-cli:installDist/.test(s.run ?? ''));
  assert.equal(builds.length, 1);
  assert.equal(builds[0]['working-directory'], 'ttrp');
  assert.match(builds[0].run, /-Pversion="\$TTRP_VERSION"/);
  assert.match(actionText, /TTRP_SRC=\$GITHUB_WORKSPACE\/ttrp/);
});

test('env/output writes propagate command failures before echo', async () => {
  const files = [...(await readdir(path.join(root, '.github/workflows'))).filter(n => n.endsWith('.yml')).map(n => `.github/workflows/${n}`), '.github/actions/toolchain/action.yml'];
  for (const file of files) {
    const text = await readText(file);
    for (const line of text.split('\n').filter(l => !/^\s*#/.test(l))) {
      if (/GITHUB_(OUTPUT|ENV)/.test(line)) assert.doesNotMatch(line, /echo\s+"[^"]*\$\(/, file);
    }
  }
});
