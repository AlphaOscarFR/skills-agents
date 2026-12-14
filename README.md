# skills-agents

A Claude Code plugin marketplace. It lists curated skills from other GitHub repos.
No skill files are copied here. Each entry points at its upstream repo and is pinned to a commit.

Every candidate is reviewed before it enters the catalog. Entries that are generic prose, stale, or broken are rejected. The rejections are listed below with the reason.

## Use in a project

Register the marketplace once per machine, or per project with `--scope project`:

```bash
claude plugin marketplace add AlphaOscarFR/skills-agents
```

Install a plugin by name:

```bash
claude plugin install gsap-skills@skills-agents
```

To pin the marketplace in a project for every collaborator, add it to `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "skills-agents": {
      "source": { "source": "github", "repo": "AlphaOscarFR/skills-agents" }
    }
  },
  "enabledPlugins": {
    "gsap-skills@skills-agents": true
  }
}
```

To have a plugin in every project without a per-project entry, put the same two keys in `~/.claude/settings.json`, or install at user scope (the default): `claude plugin install <name>@skills-agents --scope user`. Prefer this over `--scope local`, which records one install for each project and worktree.

## Core and extra

[`profiles.json`](profiles.json) puts every catalog plugin in one of two tiers:

- **core**: enabled in every AlphaOscarFR repo and on every machine. Kept small: each enabled plugin costs always-on context in every session.
- **extra**: enabled only by the repos that name it, for example `seo` in a marketing site or `hyperframes` in a video project.

gb-companion reads `profiles.json` to keep machines and repos in sync. A new core plugin reaches every repo through that sync; a new extra plugin reaches only the repos that add it.

The sync also writes `env` from `profiles.json` into the settings `env` block, which Claude Code passes to every session and the commands it runs. It currently sets `DISABLE_TELEMETRY=1`, because the core `modern-web-guidance` CLI sends each search query to Google unless it is set. Each `env` key needs a matching `envReasons` entry saying why it is there.

`scripts/profile-settings.sh` prints the settings fragment for core plus the extras you name. Merge it into a repo's `.claude/settings.json`:

```bash
scripts/profile-settings.sh              # core only
scripts/profile-settings.sh seo ai-seo   # core + two extras
```

`scripts/check-profiles.sh` fails when a catalog plugin is in no tier, is listed twice, a tier names a plugin that is not in the catalog, or an `env` key has no `envReasons` entry.

## Catalog

### Motion and video

Install as a stack. The official plugins give the API. The others give taste, timing numbers and tooling on top.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `product-launch-motion` | Launch videos from code. Voiceover-locked timing, camera rig, film grade, a mastering chain measured on the delivered file. Renders through HyperFrames. | [AbubakrChan/product-launch-motion](https://github.com/AbubakrChan/product-launch-motion) | MIT |
| `motion-broll` | B-roll as one morphing shape driven by a cursor. SAM 2 object separation, measured SFX placement, alpha ProRes for NLE drop-in. Own renderer, 6 MB. | [Barty-Bart/motion-graphics](https://github.com/Barty-Bart/motion-graphics) | MIT |
| `animate` | Animated shorts in 7 hand-drawn styles as one canvas HTML file, with a synthesized beat-mapped score. Not Remotion. | [cth9191/animate](https://github.com/cth9191/animate) | MIT |
| `hyperframes` | Official HeyGen HyperFrames. The engine's own contract: timelines, captions, local Whisper transcription, silence and filler cuts. 40 skills, loaded on demand. | [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) | Apache-2.0 |
| `remotion-skills` | Official Remotion skills. The only current source for the Remotion API. No taste layer. | [remotion-dev/skills](https://github.com/remotion-dev/skills) | none declared |
| `gsap-skills` | Official GSAP. Corrects stale model knowledge: plugins are free now, `useGSAP` hook, ScrollTrigger pitfalls. | [greensock/gsap-skills](https://github.com/greensock/gsap-skills) | MIT |
| `motion-design-principles` | LottieFiles. Library-agnostic numbers: durations per component, easing curves, exit ratios, stagger budgets. | [LottieFiles/motion-design-skill](https://github.com/LottieFiles/motion-design-skill) | MIT |
| `animate-text` | 24 text-animation recipes with exact timing, easing, stagger and playback rules, plus WAAPI, Motion and GSAP mappings. Four optional Node.js lookup scripts. Local files; no MCP or account. | [pixel-point/animate-text](https://github.com/pixel-point/animate-text/tree/main/skills/animate-text) | none declared |

`animate-text` is sourced directly from its original upstream, limited to `skills/animate-text/`. Better Design vendors the same skill, but its MCP workflow and component registry are not included. The helper scripts need Node.js 20+; the Markdown and JSON recipes can be read without Node.

Review results for `animate-text`, measured on 2026-10-14:

- An isolated marketplace install succeeded and contained only the intended skill. The checks below ran against that installed copy.
- The catalog contains 24 recipes; 20 are marked visible in the upstream showcase.
- All 48 spec/effect lookups passed from an unrelated working directory. Search returned the expected named and layout-aware effects; unknown IDs exited with an error.
- These checks cover the lookup tools and bundled data. Generated animation quality and visual parity were not benchmarked.

Known issues in kept plugins, reported upstream or to be reported:

- `gsap-skills`: the horizontal-scroll example has a `Max.max` typo and a logic error. Nine "recommend GSAP" lines are vendor steering.
- `animate`: `review.mjs` crashes when ffmpeg lacks the `drawtext` filter. Playwright must be installed globally.
- `motion-design-principles`: the spring table mixes absolute damping with damping ratio. Only `SKILL.md` is worth the context; `director/` repeats it.
- `remotion-skills`: `remotion-best-practices/` contains a second copy of the other 11 skills.
- `animate-text`: upstream has no declared license. The skill omits reduced-motion and screen-reader guidance; implementations need those checks separately. Exact showcase recipes loop by default, so request a one-shot reveal when that is the intended behavior.

### SEO, GEO, internal linking, sitemaps

Seven repos were reviewed against four needs: GEO, technical and on-page SEO, internal linking, sitemaps. One repo stands up whole. Four single-skill entries are cut from two marketing packs with a subdirectory source, so the other 200 skills in those packs never load.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `seo` | The one SEO plugin that holds up as a whole. Technical audit, the only sitemap validator found, GEO with correct crawler semantics, schema, agent readiness. 67 real Python tools. | [AgriciDaniel/claude-seo](https://github.com/AgriciDaniel/claude-seo) | MIT |
| `ai-seo` | The best GEO document reviewed. 2026-dated, sourced, splits OAI-SearchBot from GPTBot, covers llms.txt and agent readiness, warns that one run is an anecdote. | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills/tree/main/skills/ai-seo) | MIT |
| `site-architecture` | The only quantified internal-linking rule found: 5 to 10 links per 1000 words, hub and spoke, a 7-item link audit. | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills/tree/main/skills/site-architecture) | MIT |
| `seo-audit-i18n` | Audit checklist. Its hreflang and international sitemap section is the strongest found. | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills/tree/main/skills/seo-audit) | MIT |
| `seo-technical-rules` | 9 prose skills with real rules: robots per-bot table, canonical, indexing by page type, crawlability, rendering, IndexNow, XML sitemap limits and lastmod. | [kostja94/marketing-skills](https://github.com/kostja94/marketing-skills/tree/main/skills/seo/technical) | MIT |

Coverage of the four needs after this cut:

- GEO: strong. `seo` and `ai-seo` together.
- Technical and on-page SEO: strong. `seo` for tooling, `seo-technical-rules` for rules.
- Sitemaps: strong on validation and limits. `seo` has the only script. No repo covers news sitemaps.
- Internal linking: weak. Every repo is prose. No repo ships a crawler that counts inlinks or finds orphan pages. `site-architecture` is the best of the weak options. This gap needs a script written for it.

Known issues in kept SEO plugins:

- `seo`: install as `seo@skills-agents`. The upstream manifest name is `claude-seo`, and that name is reserved for marketplace entries, so details and skill prefixes use `claude-seo` (`claude plugin details claude-seo`, `/claude-seo:seo`). `/seo setup` builds a Python venv with 28 pinned deps. It adds a PostToolUse hook on every Edit and Write that spawns node and python. The script exits early when the file has no JSON-LD. One Skool community footer in the skills.
- `seo-technical-rules`: sitemap skill line 78 inverts the 50,000 URL rule. Reported upstream to be done.
- `ai-seo`: stats drift monthly. The skill itself says to re-check before quoting.

### Reverse engineering

This entry is the skill only. The tools come from the `rea-agents` MCP server (Model Context Protocol, a local tool server that the agent calls). Register the server once per machine:

```bash
claude mcp add --scope user rea -- npx -y rea-agents@6.4.0 mcp
```

Do not use `rea setup` for this. It also writes a second copy of the skill to `~/.claude/skills/reverse-engineer-anything`, which duplicates this plugin.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `rea` | Routes each target type to its first tool: native binary, Electron or ASAR, .NET, APK, firmware, HAR, browser page. Every conclusion must cite Evidence IDs and split observation, inference and unknown. Summary-first paging for large results. The maintainer skills in the same repo are left out. | [morluto/rea](https://github.com/morluto/rea/tree/main/.agents/skills/reverse-engineer-anything) | MIT |

Review results, measured on 2026-10-12 with npm `rea-agents@6.4.0` on macOS:

- The server exposes 170 tools. The `tools/list` response is 1.95 MB of JSON. Input schemas are 365 KB, and `compare_web_captures` alone is 57 KB. Expect a large context cost when the client loads all tool schemas.
- Static analysis of the Notion `app.asar` took 1 min 54 s. It returned 359 findings and 24 limitations. The analysis worker ran out of heap on 3 large webpack files and recorded each one as a limitation.
- The default run stops on an ASAR integrity mismatch for unpacked `.node` files. This is correct behavior, not a crash. The error names the flag that continues: `--integrity-policy record-and-continue`.
- Native decompilation needs Hopper, Ghidra or IDA. None was installed, so that path was not tested.

Known issues:

- The skill pin follows `main`, which is ahead of npm. At this pin, the skill documents `inspect_packet_capture`, `inspect_wasm_artifact`, `inspect_go_binary` and `inspect_sqlite_database`. Release 6.4.0 does not have them. The skill tells the agent to trust the live tool list, so the agent can recover.
- Node 22.19 or later on 22.x, 24.11 or later on 24.x, or 26 and later. The SQLite tool needs Node 24.15 or later. The optional `frida` dependency installs with the package.
- The upstream `DISCLAIMER.md` prohibits DRM and license-check bypass, anti-cheat work, and authentication bypass. Use REA only on targets you own or have authorization to examine.

### Engineering practice

Four single-skill cuts from [mattpocock/skills](https://github.com/mattpocock/skills). None of the four needs `/setup-matt-pocock-skills`, an issue tracker, or another skill. The whole 27-skill plugin is already in `claude-plugins-official`, so this catalog lists only the cuts.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `diagnosing-bugs` | The strongest skill in the pack. Build a feedback loop that can fail before you state any hypothesis. Rank 3 to 5 hypotheses that can be proved false. Tag debug logs so that they get removed. | [skills/engineering/diagnosing-bugs](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs) | MIT |
| `codebase-design` | Module design rules you can apply: the deletion test, deep modules, one adapter means a hypothetical seam, design it twice. | [skills/engineering/codebase-design](https://github.com/mattpocock/skills/tree/main/skills/engineering/codebase-design) | MIT |
| `grilling` | 328 words. Interviews you in rounds before work starts. The agent finds the facts, you make the decisions, and each question comes with a recommended answer. | [skills/productivity/grilling](https://github.com/mattpocock/skills/tree/main/skills/productivity/grilling) | MIT |
| `wizard` | Builds interactive setup scripts from a bash template. A test run wrote `.env` with mode 600 and exited 0. | [skills/engineering/wizard](https://github.com/mattpocock/skills/tree/main/skills/engineering/wizard) | MIT |

Known issues:

- `claude plugin details` estimates about 2,000 always-on tokens for each cut, but the skill descriptions are only 38 to 78 tokens. The estimate for the whole 27-skill plugin is about 3,600. The cause of the gap is not confirmed. Install only the cuts you use.
- `tdd` in the same pack calls `codebase-design`. Install both if you add `tdd` from the official listing.

One single-skill cut from [obra/superpowers](https://github.com/obra/superpowers). The cut brings no hooks: the `SessionStart` hook and `using-superpowers` sit at the repo root and are not pulled in.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `verification-before-completion` | 580 words. Before any "done", "passing" or "fixed" claim: name the command that proves it, run it, read the output, then claim. A table of what counts as proof and what does not; "the subagent said it worked" is not proof, check the diff. Red-green-revert for regression tests. | [skills/verification-before-completion](https://github.com/obra/superpowers/tree/main/skills/verification-before-completion) | MIT |

Reviewed on 2026-12-06 at 22f0b46. `SKILL.md` only: no scripts, no links to other skills or files. Always-on cost is about 50 tokens; one invocation is about 770.

Known issues:

- The description matches every success claim, commit and PR, so it fires often. It overlaps a "run the checks before you say done" rule in a CLAUDE.md, but adds the proof table.
- The tone is harsh: it calls a skipped check "lying".

The `skills/` folder of [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), core. The full plugin's hooks are left out: a SessionStart, SubagentStart and UserPromptSubmit hook that inject the ruleset and a codebase map into every session and subagent, a band UI module above the prompt, a per-project cost CSV under `~/.config/ponytail/` with an optional webhook, and a statusline setup nudge.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `ponytail` | Lazy senior dev mode, 592 words: the smallest change that fully solves the task. A 6-step ladder (skip it, reuse the codebase, stdlib, installed dependency, one line, minimum code), but finish every caller, test and fixture the change breaks. Never cut validation, data-loss error handling, security or accessibility. Non-trivial logic leaves one small test. Deferrals are marked `shortcut: <limit>, <when to upgrade>`. Levels `lite`, `full`, `ultra`. Also `/ponytail-review` (reads the code a change touches, not only the diff), `/ponytail-audit` (whole repo, ranked), `/ponytail-debt` (lists `shortcut:` comments), `/ponytail-task-to-pr`, `/ponytail-help`, `/ponytail-gain`. | [skills/](https://github.com/DietrichGebert/ponytail/tree/main/skills) | MIT |

Added on 2026-12-14 at 5cc6136 (after release v5.4.0):

- An isolated marketplace install contained the 7 skills and the upstream `skills/plugin.json`; no hooks, agents or MCP servers. The upstream `"skills": "."` is not picked up, so the entry sets `skills: ["."]`. Always-on cost is about 830 tokens. One invocation is about 1,100 tokens (`ponytail`) to 2,800 (`ponytail-task-to-pr`).
- `SKILL.md` files only: no scripts, no network calls. `/ponytail-task-to-pr` commits, pushes, opens a PR and posts review comments with `gh`. Its description says to run it only when called by name; it never merges.

Known issues:

- Without the SessionStart hook, `ponytail` is not on by default: it fires on its description ("any coding task") or `/ponytail`. The level set by `/ponytail lite|full|ultra` lasts only for the conversation.
- `/ponytail-help` documents `/ponytail band`, which needs the hooks and does nothing here.
- "Lazy" pulls against a CLAUDE.md that asks for structural fixes beyond the request. The skill keeps the codebase's structure and does not cut tests or safety, but it pushes back on unrequested refactors.
- `/ponytail-review` and `/ponytail-audit` overlap `open-code-review`, `security-audit` and the built-in `/code-review`. Not compared in depth.
- The benchmark numbers in the upstream README are the author's own and were not reproduced.

### Code review

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `open-code-review` | Alibaba's two portable skills. `open-code-review` runs the `ocr` CLI: fixed code selects files, groups them and attaches per-language rules, then an LLM reviews each group. `open-code-review-delegate` needs no LLM in `ocr`: it selects files and rules, and Claude does the review. | [alibaba/open-code-review](https://github.com/alibaba/open-code-review/tree/main/skills) | Apache-2.0 |

Install the CLI first: `npm i -g @alibaba-group/open-code-review`. Delegate mode is the best fit inside Claude Code. It needs no API key and adds no second bill.

Review results, measured on 2026-10-12 with `ocr` 1.12.13 on macOS:

- A scratch repo with 5 planted bugs: SQL injection, XSS through `innerHTML`, a null dereference, a Go map written from goroutines with no lock, and a `*` dependency version. `ocr review` found all 5 and 2 more valid issues, with no false positives. 16 s, 41,364 tokens, Sonnet 5.5.
- These were textbook bugs. The test shows that the pipeline works. It does not measure recall on real code.
- File selection excluded the lockfile and the Markdown file. The rules are specific to each language, for example the Go 1.22 change to loop variables.
- Inside Claude Code, `ocr` reads `ANTHROPIC_BASE_URL` and `ANTHROPIC_AUTH_TOKEN` from the environment and needs only `ANTHROPIC_MODEL`. Each review bills the same account as the session.
- Telemetry is off by default. This was checked in `internal/telemetry/config.go`.
- The upstream claim of 1/9 of the tokens of Claude Code is not verified here.

Known issues:

- The skills come from the repo's root `skills/` folder. Upstream also ships a Claude Code plugin with two slash commands, but its `/review` applies fixes without asking. The skill asks first unless you say "review and fix".
- When `ocr` is missing, the skill tells the agent to run `npm i -g` without asking you.
- The repo holds a second copy of each skill under `plugins/open-code-review/skills/`. The two copies already differ.
- The npm install script places a native binary for your platform.

### Security

| Plugin | What it does | Source | License |
|---|---|---|---|
| `security-audit` | Multi-phase security audit run by the coding agent before a release: reconnaissance, hunting by attack class, validation and a JSON findings report checked by two local Node.js validators. | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill/tree/main/skills/security-audit) | MIT |

| `static-analysis` | Trail of Bits. Runs real SAST tools: CodeQL taint tracking and Semgrep with curated rulesets (including Trail of Bits rules), merges the results into SARIF, and a third skill parses SARIF. It gives `security-audit` tool output to validate; the two do not overlap. | [trailofbits/skills](https://github.com/trailofbits/skills/tree/main/plugins/static-analysis) | CC-BY-SA-4.0 |

Reviewed on 2026-10-26 at c1c8a8c: Markdown guides plus `validate-findings.cjs` and `validate-coverage-ledger.cjs` (fs/path only, no network, no install scripts or hooks).

Review results for `static-analysis`, measured on 2026-12-06 at 149d7b2 (plugin 1.5.1) with semgrep 1.188.0:

- An isolated marketplace install contained 3 skills (`codeql`, `semgrep`, `sarif-parsing`), no hooks, agents or MCP servers. Always-on cost is about 350 to 400 tokens. One invocation costs about 2,800 to 3,400 tokens before references.
- It also ships two Workflow scripts, `/static-analysis:semgrep-scan` and `/static-analysis:codeql-build`. The semgrep workflow skips the ruleset approval step that the skill asks for.
- Upstream tests: `run_workflow_tests.sh` passed all assertions; `run_scan_tests.sh` passed 103 of 104. The one failure is the include-glob bug below.
- A scratch Flask app with a planted SQL injection, scanned from outside the project: found `tainted-sql-string` and `sql-injection-db-cursor-execute`; `merge_sarif.py` merged 5 SARIF files into 2 findings. About 9.5 s.
- Needs semgrep and/or the CodeQL CLI, plus `jq` and `uv`. It installs nothing; it prints install hints. Every semgrep call passes `--metrics=off`. It still uses the network: `p/*` rulesets from semgrep.dev, third-party rule repos cloned at runtime, CodeQL packs from GHCR.
- Not tested: CodeQL and Semgrep Pro.

Known issues:

- `skills/semgrep/scripts/run-scans.sh` line 556 lets the shell expand include globs against the current directory. From a project root with a top-level `manage.py`, `--include=*.py` became `--include=manage.py`: the same scan found 0 issues and still reported success. Any root `main.go`, `setup.py`, `next.config.js` or `vite.config.ts` triggers it. Until upstream fixes it, run the scan from a directory with no source files, and distrust a low `filesScanned` in `scans.json`. Fix submitted upstream as [trailofbits/skills#545](https://github.com/trailofbits/skills/pull/545); re-pin once it merges.
- The semgrep skill points to `semgrep-rule-creator` and `variant-analysis`, which are separate Trail of Bits plugins and not in this entry.
- CC-BY-SA-4.0 is share-alike. This catalog only references the repo, so nothing here is bound by it; do not paste upstream text into this README.

### Design

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `impeccable` | One skill with 24 `/impeccable` commands: `shape`, `critique`, `audit`, `polish`, `typeset`, `layout`, `harden` and more, one reference file each. A loader reads `PRODUCT.md`, `DESIGN.md` and surface briefs before work starts. A rule-based detector names AI tells such as gradient text and glow shadows. Prose-only design skills have neither the loader nor the detector. | [pbakaus/impeccable](https://github.com/pbakaus/impeccable/tree/main/plugin/skills/impeccable) | Apache-2.0 |

Reviewed on 2026-10-26 at 6743a34 (skill 4.7.1, engine 0.1.17):

- Only `plugin/skills` is referenced. The upstream plugin also registers `SessionStart`, `PostToolUse` (Edit/Write) and `Stop` hooks. These run the engine in every session of every project. Use `/impeccable hooks on` to turn on the detector hook for one project.
- The four upstream subagents are also left out. A marketplace entry cannot keep them and drop the hooks: the upstream `plugin.json` declares components, so a non-strict entry fails to load. The skill uses `reference/degraded/*.md` when the subagents are missing.
- The first run downloads a native engine binary from the GitHub release `engine-v<version>`, about 18 to 22 MB for each platform. The launcher checks its sha256 against `engine-checksums.txt` in the pinned commit and caches it in `~/.impeccable/bin/<version>/`. It also writes `~/.impeccable/update-check.json`. No Node is needed.
- Tested in a scratch project: `engine-probe` returned `impeccable-engine 0.1.17`. `context` returned its directives. `detect` flagged `gradient-text` on a planted heading. `hooks on` wrote only `.impeccable/config.json` and `.impeccable/config.local.json`, and `hooks reset` removed both.
- Not tested: `live`, `generate`, image generation and the subagent flows.
- Installed size is 2.2 MB, with a 1.1 MB font index and a 550 KB browser script. Always-on cost is about 2,200 tokens. One invocation costs about 5,900 tokens.
- Maintenance risk: upstream releases a new engine every few days. An old pin works only while its engine release stays published.

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `interrupt-ui` | Interrupts every animation halfway and fixes the ones that jump, restart, ignore clicks or block the page. A concrete test list (reverse mid-open, five toggles a second, Escape, click-through while closing, grab a moving drawer) and a cause-to-fix table: keyframes to transitions with `@starting-style`, stale `key`s, `isAnimating` guards, `AnimatePresence mode="wait"`, overlays that keep catching clicks, stale timeouts, springs from the current velocity. | [emilkowalski/skills](https://github.com/emilkowalski/skills/tree/main/skills/interrupt-ui) | MIT |

Reviewed on 2026-12-09 at fba220c:

- Prose only, one `SKILL.md` of 70 lines. No scripts, hooks or network calls. The `git-subdir` entry loads this one skill; the other 21 skills in the upstream repo are not reviewed.
- Its first reply on a bare invocation is a fixed one-line greeting. Give it a task in the same message.
- It drives the app in a browser and reads computed styles frame by frame. Its own rule limits that to demo data on a local or test environment.

### Writing

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `humaniseur-fr` | French-only review of AI writing patterns. 38 patterns measured on French text, not translated from English: « crucial », « également », « notamment », anglicisms such as « faire du sens », clauses in -ant, em dashes, guillemet and apostrophe typography, uniform rhythm. A three-signal density rule, a one-pass limit and a register guard against over-correcting. | [samber/cc-skills](https://github.com/samber/cc-skills/tree/main/skills/humaniseur-fr) | MIT |

Reviewed on 2026-12-07 at e5d716e (skill 1.1.3):

- Prose only, one `SKILL.md` of 623 lines and an `evals/evals.json`. No scripts, hooks or network calls. The upstream `plugin.json` declares no components, so the `git-subdir` entry loads the one skill.
- Tested blind against an unguided reviewer on five pages of a French marketing site, judged by a third model: it found about three times as many real tells (43 against 14) and won 47.5 to 41 out of 60.
- Weak spot: it rewrites by default and four of its 43 rewrites dropped a caveat the page needed. Pair it with a truthfulness pass on every rewrite.
- No English counterpart is in the catalog. Upstream points English text to its `humanizer-en-asd-ste100` skill, not reviewed.

### Web platform

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `modern-web-guidance` | Google Chrome's guidance for current HTML, CSS and client-side JS. The skill calls an `npx` CLI that searches 211 short vanilla guides and returns the matching ones. Topics include `closedby` dialogs, popovers, anchor positioning, view transitions, forms, accessibility, Core Web Vitals, sanitization and built-in AI. Each guide states its Baseline status and a fallback. A second skill, `chrome-extensions`, covers Manifest V3 and Chrome Web Store publishing. | [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) | Apache-2.0 |

Reviewed on 2026-11-16 at 4dd9683 (release v1.0.0). Bumped on 2026-11-27 to 2b4aa13 (release v1.0.2): guide-content updates, 2 new guides, `SKILL.md` asks for English queries; no new hooks, agents or MCP servers.

- An isolated marketplace install contained 2 skills, no hooks, agents or MCP servers. Always-on cost is about 700 tokens. One invocation costs about 3,400 tokens (`modern-web-guidance`) or 9,800 tokens (`chrome-extensions`).
- `search "light dismiss dialog"` returned `light-dismiss-a-dialog` first, in about 1 s. `retrieve` returned the guide with `closedby="any"` and `::backdrop` styling.
- The pin covers only `SKILL.md`. The skill runs `npx -y modern-web-guidance@latest`, so the CLI and guide corpus are unpinned and download from npm (16 MB unpacked) on first use. Node 22 or later.
- Telemetry is on by default. A detached watchdog process posts each search query text, the retrieved guide IDs, OS, the detected agent and bucketed latency to `play.googleapis.com`. Set `DISABLE_TELEMETRY=1` to turn it off. The `profiles.json` sync sets it for you (see [Core and extra](#core-and-extra)).
- The skill tells the agent to run it first for all HTML/CSS/JS work and to end each response with a `### Modern Web Guidance` disclosure section.
- Not tested: `legacy-scan` and the `chrome-extensions` skill.

### Owner workflow

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `owner-skills` | The owner's own workflow: `/fix-red-prs` (one subagent per red PR, fix, wait for green, merge; conflicts always resolved, Tier C stays his merge), `/merge` (ship one PR), `/needs-me` and `/unhold` (walk gb's Needs you and held items one at a time, applying each answer through gb), `/perfect` (universal execution-bar modifier pushing any agent to 10x ambition, craft and verified delivery), `/smart` (one task run as three parallel subagents on Fable 5.2, Gemini 4 Neon and GPT-6.3 Astra at high effort, then verified and merged into one result). | [AlphaOscarFR/owner-skills](https://github.com/AlphaOscarFR/owner-skills) (private) | none |

Added on 2026-12-09 at c1d6907, core; bumped on 2026-12-10 to 364d23b (`/perfect`) and on 2026-12-13 to d7ab5d5 (`/smart`):

- Our own repo, not a third-party upstream, so the review is the owner's use, not a score. It is private: a machine needs GitHub access to AlphaOscarFR over HTTPS. The msa2 sync host has it through `gh auth git-credential`.
- An isolated marketplace install contained the 4 skills and the `fix-red-prs` listing script, which ran from the installed copy.
- Before this, the 4 skills lived only in `~/.claude_ccs/skills` on one Mac, unversioned. Edit them in owner-skills, then refresh the pin here.

### Agent tooling

| Plugin | What it adds | Upstream | License |
| --- | --- | --- | --- |
| `mcp-builder` | Anthropic's guide to building an MCP server in four steps: research, implement, review, evaluate. The TypeScript guide covers SDK v2 and keeps a v1 guide, with the migration codemod. A method for writing evaluation questions and a harness that runs them. | [anthropics/skills](https://github.com/anthropics/skills/tree/main/skills/mcp-builder) | Apache-2.0 |

Reviewed on 2026-12-06 at c82f95b:

- An isolated marketplace install contained 1 skill, no hooks, agents or MCP servers, and nothing outside its folder. Always-on cost is about 60 tokens. One invocation is about 1,770 tokens; each of the 5 reference guides adds 3,900 to 5,700 when read.
- `evaluation.py` with `mcp<2` connected to a scratch stdio FastMCP server, listed its tool and loaded one task. The model call was not run: it bills the Anthropic API and needs `ANTHROPIC_API_KEY`.

Known issues:

- `evaluation.py` fails to import on `mcp` 2.x (`streamablehttp_client`). Install `mcp<2` in its venv. The Python guide also uses the 1.x `FastMCP` import, but tells the agent to read the python-sdk `main` README, which documents 2.x.
- The default evaluation model, `claude-3-7-sonnet-20250219`, is retired. Always pass `--model`.
- `-a` and `-e` take several values, so they swallow `evaluation.xml` when it comes last, as in every documented example. Repeated `-e` keeps only the last one. Put the XML file first and give one `-e` with all values.
- May overlap `mcp-server-dev` in `claude-plugins-official`. Not compared in depth.

## Self-hosted services

Local backends that skills and MCP servers can call instead of a paid cloud API. Not plugins: nothing here is in `marketplace.json`. Each one runs upstream's prebuilt images, pinned by digest.

| Service | What it gives | Folder | Upstream | License |
| --- | --- | --- | --- | --- |
| Firecrawl | Scrape, crawl, map and search API on `127.0.0.1:3002`, no account or credits. Works with `firecrawl-mcp` and the JS SDK. No Fire-engine anti-bot; AI extraction needs your own model. | [`self-hosted/firecrawl`](self-hosted/firecrawl/README.md) | [firecrawl/firecrawl](https://github.com/firecrawl/firecrawl) | AGPL-3.0 |

## Rejected

Reviewed in full and left out. Each one was installed, read, and where possible run.

| Repo | Reason |
| --- | --- |
| [charlie947/motion-graphics-skills](https://github.com/charlie947/motion-graphics-skills) | 11 of 15 skills are paste-this-prompt templates with no technique. Newsletter promo and model pinning inside the skills. The 4 useful skills cannot be installed alone: a marketplace `skills` list adds to the default scan, it does not replace it. |
| [howseen-ai/claude-motion-design](https://github.com/howseen-ai/claude-motion-design) | Best render engineering of the batch, but it is a personal lab notebook. Step 0 reads a file on the author's desktop. Eight referenced engine files are not in the repo. Hard-coded URLs and output paths. |
| [nateherkai/hyperframes-student-kit](https://github.com/nateherkai/hyperframes-student-kit) | About 413 MB of video committed to git. Five vendored copies of official HyperFrames skills, stale by hundreds of lines, with names that collide with the official plugin. Default transcription is ElevenLabs only. `cut-mistakes` is the one unique skill. |
| [whaleyxbt/claude-motion](https://github.com/whaleyxbt/claude-motion) | The sound engine and beat-sheet loop are real and measured. But the skills only work with the cloned repo as the working directory, and a plugin install pulls 293 MB of `node_modules`. Worth revisiting if upstream makes the skills path-independent. |
| [haidrrrry/claude-remotion-skill](https://github.com/haidrrrry/claude-remotion-skill) | Generic rules Claude already applies. Stale against the current Remotion API. Everything in it is covered by `remotion-skills`. |
| [199-biotechnologies/motion-dev-animations-skill](https://github.com/199-biotechnologies/motion-dev-animations-skill) | Framer Motion basics Claude already knows. Eight referenced files do not exist. Ships its own deployment diary and a `SKILL.md.backup`. |
| [zubair-trabzada/geo-seo-claude](https://github.com/zubair-trabzada/geo-seo-claude) | Wrong on the facts that matter. Says GPTBot governs ChatGPT Search when OAI-SearchBot does. Lists a crawler Anthropic does not document. Calls FAQPage still restricted. A quarter of the words are an agency CRM. Its llms.txt generator emitted garbled text and a fabricated contact address. |
| [TheCraigHewitt/seomachine](https://github.com/TheCraigHewitt/seomachine) | A content-ops workspace, not a skill pack. Every script hard-requires DataForSEO. Five agents hardcode one client name. 20 of 25 skills are CRO and ads. |
| [Ryze-AI-Adgent/open-seo-mcp-skills](https://github.com/Ryze-AI-Adgent/open-seo-mcp-skills) | 7 of 8 skills are dead without a hosted MCP server and account at get-ryze.ai. A product onboarding funnel in SKILL.md form. |
| [irinabuht12-oss/marketing-skills](https://github.com/irinabuht12-oss/marketing-skills) | No LICENSE file. 41 of 49 skills are ads. GEO skills are 350 words each, half product copy, zero scripts. Content shipped three times in the repo. |
| coreyhaines31/marketingskills, the other 46 skills | Generalist marketing pack. CRO, ads, email, pricing, churn. Out of scope. The three kept skills are listed above. |
| kostja94/marketing-skills, the other 163 skills | 172 skills nested four levels deep, invisible to a plugin loader. Internal-links skill is 496 words with no method. Only the technical subtree is kept. |
| [motiondivision/motion](https://github.com/motiondivision/motion) | A library, not a skill. Its skill folders are for contributors to the library. |
| [remotion-dev/remotion](https://github.com/remotion-dev/remotion) | A library, not a skill. Use `remotion-skills` for the agent guidance. |
| mattpocock/skills, the other 23 skills | 7 skills need `/setup-matt-pocock-skills` and an issue tracker, and together they are a workflow system that competes with GSD and superpowers. `tdd`, `writing-for-agents` and `domain-modeling` are good but overlap skills already installed. `grill-me` and `grill-with-docs` are one-line wrappers. The `misc/` git guardrail misses `git -C <dir> push` and `gh pr merge`. `in-progress/` is beta. |
| [anthropics/skills](https://github.com/anthropics/skills) `webapp-testing` | 466 words of basic Playwright advice. Its `with_server.py` helper pipes the server's output and never reads it, so a server that logs about 1 MB froze. With `cd x && server` it stops only the shell and leaves the server listening. Examples write to `/mnt/user-data/outputs/`, a claude.ai path. The Playwright MCP covers the same ground. |
| [anthropics/skills](https://github.com/anthropics/skills) `skill-creator` | Already in `claude-plugins-official` with identical files, except the `LICENSE.txt` copyright line. Install it from there. Following its own steps produces an empty benchmark. Its validator rejects valid Claude Code frontmatter such as `argument-hint`. |
| [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) `react-best-practices` | No LICENSE file in the repo; MIT is only claimed in frontmatter. Misses Next 16 Cache Components and React 19 action hooks. Several memo and micro-optimisation rules are moot under React Compiler. The hydration-flicker rule causes the hydration warning it says it avoids. |
| [supabase/agent-skills](https://github.com/supabase/agent-skills) `supabase-postgres-best-practices` | Mostly Postgres advice Claude already applies. Tested on Postgres 16: the security-definer RLS snippet fails with `permission denied for function`, and its "evaluated once" wrapper runs as a per-row SubPlan. The description lists pg_cron, pgmq, pgvector and triggers that no rule covers, so it fires on every SQL task. |
| [obra/superpowers](https://github.com/obra/superpowers) `systematic-debugging` | Duplicates `diagnosing-bugs` and contradicts it: one hypothesis at a time instead of 3 to 5 ranked. Links to `superpowers:` skills that a standalone cut does not have. `find-polluter.sh` splits file names on spaces and exits 1 on success. Only `verification-before-completion` is kept. |

## Add a skill

1. Install the candidate from its repo and read every `SKILL.md`. Run its scripts.
2. Score it on substance, actionability, restraint, maintenance risk and overlap with what is already here.
3. Add one entry to `.claude-plugin/marketplace.json`. Set `source.sha` to the current upstream HEAD. Use a `skills` array when the `SKILL.md` files are not under `skills/` or at the repo root. Use `git-subdir` when the plugin is a subfolder, else `url`. Always give the full `https://github.com/<owner>/<repo>.git` URL: Claude Code clones `owner/repo` shorthand and `github` sources over SSH, which fails on machines without a GitHub SSH key, such as the msa2 sync host. `scripts/check-profiles.sh` rejects anything else.
4. Add its name to `core` or `extra` in `profiles.json`, then run `claude plugin validate .` and `scripts/check-profiles.sh`.
5. Add a row to this README, in the catalog or in the rejected table.

## Refresh pins

`scripts/update-pins.sh` reads every entry, fetches the upstream HEAD for its `ref`, and rewrites `sha`.
It prints each change. Review the diff, then commit.

```bash
scripts/update-pins.sh
```

Users get the new version with `claude plugin marketplace update skills-agents` followed by `claude plugin update <name>@skills-agents`.
