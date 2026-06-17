# Discourse Development

## Plugins

### discourse-invite-tree (Complete)
Location: `~/dev/discourse-invite-tree`
Repository: https://github.com/ducks/discourse-invite-tree
Purpose: Visualize user invite relationships as an ASCII tree (Lobsters-style)
Status: Version 1.0 - Complete and published
Stack: Ruby controller with recursive SQL query, Glimmer components (.gjs),
route at `/invites/tree`, test data generator included.
Design Philosophy: Minimal and unopinionated, easy to customize

### discourse-yaks (Active Development)
Location: `~/dev/discourse-yaks`
Purpose: Virtual currency system - users earn and spend "Yaks" on premium
post/topic features
Status: Version 20251012 - Backend + frontend complete, expiration system
working. Full wallet system, transaction logging, frontend UI, post
highlighting, topic pinning, modular service layer, feature expiration.
Next: Implement remaining features (post pin, post boost, custom flair),
build earning system, add Guardian authorization checks.

### discourse-transit-tracker (In Progress)
Location: `~/dev/discourse-transit-tracker`
Purpose: Transforms forum into live departure board for planes/trains/transit
Status: Working but not complete
Key Features: Split-flap display UI, GTFS import (Amtrak, NYC MTA),
AviationStack API for flights, real-time countdown timers.
Notable: Handles 500k+ MTA stop times, 6-hour window to avoid 19GB RAM usage

### discourse-kanban
Location: `~/discourse/discourse-kanban`
Purpose: Kanban boards with optional topic backing and board-level ACLs
Symlinked into `~/discourse/discourse/plugins/`

## Patterns

- ALWAYS FOLLOW FRAMEWORK PATTERNS AND BEST PRACTICES: Before implementing ANY
  feature, research existing patterns in the codebase
  - Search for similar implementations first
  - Use proper component structures (admin pages, modals, forms)
  - Don't wing it - match established patterns exactly
  - Admin plugin pages MUST use `admin-config-page`, `d-page-header`,
    `admin-plugin-config-page` structure
