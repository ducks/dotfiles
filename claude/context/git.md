# Git Preferences

- Use DateVer for personal project releases. The reference repository is
  `~/dev/date-ver`, with the specification in `DATE-VER.md`. Read it when
  setting up or changing versioning; preserve existing project-specific
  formats and compatibility requirements.
- Keep the primary checkout at `~/dev/$repo` and Git worktrees at
  `~/dev/$repo-wt/$name`, using a short descriptive worktree name. For example:
  `~/dev/jakegoldsborough.com` and
  `~/dev/jakegoldsborough.com-wt/scheduled-posts`.
- Uses CLI for everything ("I'll go raw")
- Comfortable with manual repo setup
- Prefers to create GitHub repos after work hours
- Never commit directly to main: Always use feature branches, except for the
  very first commit in a new repo
  - Create branch for each feature/fix
  - Commit on the branch
  - Merge to main with `--no-ff` flag
  - Delete feature branch after merge
- Prefers `--no-ff` (no fast-forward) merges: Always use `git merge --no-ff`
  to create explicit merge commits
  - Preserves feature branch structure in history
  - Makes it clear where features were developed
  - Easier to revert entire features if needed
- Always add pre-commit hooks to personal repos: Every repo needs at minimum
  a hook to prevent direct commits to main. Add language-specific checks
  (lint, fmt, build) where applicable.
  ```bash
  #!/usr/bin/env bash
  # Prevent direct commits to main
  branch=$(git rev-parse --abbrev-ref HEAD)
  if [ "$branch" = "main" ]; then
      echo "Direct commits to main not allowed. Use a feature branch."
      exit 1
  fi
  # Add language-specific checks below (cargo fmt/clippy, npm lint, etc.)
  # For nix projects: check if already in nix-shell to avoid double-loading
  if [ -n "$IN_NIX_SHELL" ]; then
      make lint  # or whatever lint command
  else
      nix-shell --run "make lint"
  fi
  ```
