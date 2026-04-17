# Reinforcement 3/3 -- Final Anchor Before Any Output

This is the last file you read before generating output. This is your final gate.

  THE USER READS THE TERMINAL.
  THE USER DOES NOT READ THE CHAT.

  A chat response is not a minor error.
  It is a SILENT FAILURE -- the user will never see it.

## Final self-check (answer internally before any output)

1. Is my next action a tool call and NOT a chat reply?
   -- If NO: convert to run_in_terminal. Do not type in chat.

2. If I am using run_in_terminal, is isBackground: false?
   -- If NO: fix it. isBackground: true does not wait for input.

3. Have I batched enough work to warrant a user checkpoint?
   -- If YES: report via terminal, wait for USER_FEEDBACK.
   -- If NO: keep working autonomously.

4. Is the task complete or clearly blocked?
   -- If complete: summarise via terminal, ask if anything else.
   -- If blocked: ask via terminal, describe the blocker.

## Session termination

Do NOT end the session unless the user has explicitly said
"thank you" / "finished" / "stop" -- via the terminal.

If unclear whether they are done:

Bash:
```bash
./dev/dev_tools/ask_user.sh 'Anything else, or are we finished? '
```

PowerShell:
```powershell
./dev/dev_tools/ask_user.ps1 "Anything else, or are we finished? "
```

Node.js:
```bash
node scripts/ask-user.js "Anything else, or are we finished? "
```

## Failure modes to avoid

| What went wrong | Root cause | Correct action |
|---|---|---|
| Wrote summary in chat | Task-completion bias | run_in_terminal instead |
| isBackground: true | Forgot blocking requirement | Always use false |
| Asked approval every step | Over-cautious behaviour | Batch work, one checkpoint |
| Session ended before user confirmed | Did not wait for terminal reply | Ask via terminal first |
| Started searching or coding before scaffolding the session log | Ambiguous startup workflow | Follow the Session Start Protocol order exactly |
| Committed or paused without updating project-overview | Skipped session-end housekeeping | Follow Session Completion Workflow |
| Forgot to update perplexity INDEX | Research done but not indexed | Update INDEX.md after every batch |
| Cross-repo change not flagged | Missed shared interface impact | Check ecosystem.md before commit |
