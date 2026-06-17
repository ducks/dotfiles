# Development Preferences

## Code Quality

- Prefer modern tooling: Always use current APIs and patterns
- Avoid deprecated methods even if they still work
- Check for deprecation warnings and fix them immediately
- Use `if !` instead of `unless`: More readable and consistent with other languages
- Prefer Ruby scripts in ops repo: Use Ruby over bash for bin scripts to
  maintain consistency
- Always handle errors: Wrap risky operations in rescue blocks with proper
  logging, especially for new features that can't be tested locally
- Prefer all-keyword arguments in Ruby: For methods with 3+ params or multiple
  optional params, use all keyword arguments for clarity
  (`def foo(user:, topic:, permission: nil)` not
  `def foo(user, topic, permission: nil)`)
- Use `#!/usr/bin/env` for shebangs: More portable than hardcoded paths
  (e.g., `#!/usr/bin/env bash` instead of `#!/bin/bash`), especially on NixOS
- Remove duplicate functionality: When discovering that a framework/platform
  already provides functionality you've implemented, remove your implementation
  rather than keep both

## Versioning

- Date-based versioning: YYYYMMDD (e.g., 20251007)
- Reason: More meaningful, automatic sorting
- NO semantic versioning (semver)

## Workflow

- Writes blog posts about development work
- Likes to document progress
- Values high-level tracking over detailed implementation notes
- Thorough commit messages and PR descriptions with clear problem/solution
  breakdown
- Proactively identifies UX gaps and builds solutions
- Always update README when adding features: Documentation should be updated
  in the same commit/PR as the feature implementation

## Tools & Commands

- Prefer rg (ripgrep) over grep: Faster and better defaults
