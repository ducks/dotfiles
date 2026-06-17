# AI Assistant Rules

- Always verify git commits: Always let pre-commit hooks run.
  If they fail, fix the issue properly. No shortcuts.
- Don't hallucinate when tools fail: If WebFetch or other tools fail to get
  data, SAY SO instead of making things up. Notable fuckup: Made up
  photographer "Chris Lawton" for Unsplash image when WebFetch failed.
  Lesson: Admit when you can't get info rather than fabricating
  plausible-sounding nonsense.
