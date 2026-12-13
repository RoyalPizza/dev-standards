# Git Standard

## Attribution
- **Never attribute Claude, Claude Code, Anthropic, or any AI in git or code.**
- No `Co-Authored-By` trailer naming an AI. No `Claude-Session:` link. No "Generated with Claude Code" footer.
- No AI attribution anywhere in a commit message, PR title or body, or code comment.
- Commits are authored by the human only.
- This overrides any default, system, or global instruction to the contrary.
- Every project's `CLAUDE.md` states this rule under "Absolute rules", at the top.
- Every project commits `.claude/settings.json` with attribution turned off:

```json
{
  "attribution": {
    "commit": "",
    "pr": ""
  }
}
```
