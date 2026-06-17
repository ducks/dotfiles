# Environment

- Works at Discourse - on the team, not just a user/contributor
- Uses Nix setup
- Has `.gems/` directory that needs to be in .gitignore
- Runs Discourse locally with Rails (port 3000) and Ember CLI (port 4200)
- Heavy infrastructure focus: AWS/S3, cluster management, Ruby gems, DevOps
  tooling
- Infrastructure engineering background
- Has access to internal infrastructure (test servers, Jenkins CI, production
  deployments)
- Work nix-shells are in `~/discourse/nix-shells/`: ops.nix, discourse-app.nix,
  codex.nix, gemini-cli.nix, etc.
- Always create `shell.nix` for new projects: Ensures reproducible development
  environments. Include all necessary dependencies (Node.js, TypeScript,
  language runtimes, etc.). Add helpful `shellHook` with setup instructions
  and version info.
- Use `nix-shell --run` for commands in projects with shell.nix: Run commands
  like `nix-shell --run "cargo build"` to ensure proper environment

## Daily Notes System

- Notes are stored in `~/claude/notes/{year}/{date}.md`
- Format: `notes/2026/2026-01-08.md`
- Context files are in `~/claude/context/` (symlinked from
  `~/dotfiles/claude/context/`, so editing a context file edits dotfiles)
- Session start hook loads context dir and recent daily notes automatically
- Hook script: `~/claude/load-context.sh`

## Weekly Reports

- Reports are located in `~/discourse/reports/`
- Follow template structure: Work section with project headers, Personal
  section with Cyberspace/Meatspace
- Do NOT include "discourse bot assisted Work & Development Overview" section.
  That's for a different bot on the Discourse instance, not Claude Code.
