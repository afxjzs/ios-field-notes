# Templates

Copy what you need into your app's repo. The scripts expect to live in `scripts/` at the repo root.

| File | What it's for |
|---|---|
| [agent-instructions-snippet.md](agent-instructions-snippet.md) | A block to paste into your agent's instructions file so it finds these notes |
| [scripts/sideload.sh](scripts/sideload.sh) | Clean Release build, install, launch on an iPhone. Stamps a build number, checks the built app exists, and verifies a nested watch app's signature if you have one. |
| [scripts/relaunch.sh](scripts/relaunch.sh) | Launch the installed app without rebuilding (after a "Locked" launch failure) |
| [scripts/device-id.sh](scripts/device-id.sh) | Shared by both: picks the device from the argument or `scripts/local.env`, says which, and stops if there's none |
| [scripts/local.env.example](scripts/local.env.example) | Copy to `scripts/local.env` (git-ignore it): device id, project, scheme, bundle id |
| [scripts/check-sensitive.sh](scripts/check-sensitive.sh) | Commit guard: blocks added lines and commit messages containing listed personal values; refuses to run without its list |
| [scripts/sensitive-patterns.example](scripts/sensitive-patterns.example) | Copy to `private/sensitive-patterns.txt` (git-ignored) and list your values |
| [githooks/pre-commit](githooks/pre-commit), [githooks/commit-msg](githooks/commit-msg) | Copy to `.githooks/`, then `git config core.hooksPath .githooks` |

## Setup

```bash
cp -R templates/scripts <your-app>/scripts
mkdir -p <your-app>/.githooks <your-app>/private
cp templates/githooks/* <your-app>/.githooks/
chmod +x <your-app>/scripts/*.sh <your-app>/.githooks/*
cp <your-app>/scripts/local.env.example <your-app>/scripts/local.env
cp <your-app>/scripts/sensitive-patterns.example <your-app>/private/sensitive-patterns.txt
printf 'scripts/local.env\nprivate/\nbuild/\n' >> <your-app>/.gitignore
git -C <your-app> config core.hooksPath .githooks
```

`check-sensitive.sh` looks for its list at `private/sensitive-patterns.txt`, or wherever
`SENSITIVE_PATTERNS_FILE` points. Background: [../agent-habits/public-repo-hygiene.md](../agent-habits/public-repo-hygiene.md).
