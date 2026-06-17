# Multi-LLM Orchestration

Uses llm-mux (`~/dev/llm-mux`) to route prompts to multiple LLM backends,
run them in parallel, and orchestrate multi-step workflows.

Backends configured: Claude, Codex, Gemini, Ollama, OpenAI-compatible APIs

Config location: `~/.config/llm-mux/config.toml`

## When to Use llm-mux vs Handle Directly

Handle myself (Claude) when:
- I already have context from the conversation
- Task requires back-and-forth discussion
- Need to use my tools (Read, Edit, Bash, etc.)
- Quick questions or explanations
- Most everyday tasks

Use llm-mux when:
- Running multi-step workflows (code review, security audit, bug hunt)
- Want multiple LLM perspectives in parallel (parallel execution strategy)
- Need knowledge persistence across sessions (SQLite memory store)
- Orchestrating complex analysis across a codebase

## Common Invocation

```bash
# Run a workflow
llm-mux run review

# Run with args
llm-mux run investigate-alert --arg alert_id=123

# Validate a workflow
llm-mux validate my-workflow.toml
```

## Workflow Location

Project workflows live in `.llm-mux/workflows/` in each repo. Global/example
workflows are in `~/dev/llm-mux/examples/workflows/`.
