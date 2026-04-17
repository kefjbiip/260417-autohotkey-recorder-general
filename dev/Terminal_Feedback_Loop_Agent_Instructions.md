# Terminal Feedback Loop: Agent Implementation Guide

## Purpose

This document provides explicit, step-by-step instructions for AI agents to correctly implement the terminal-based user feedback workflow. This is a hardened, battle-tested solution to the problem where AI agents write responses in the chat panel that the user never reads.

**CRITICAL**: This workflow replaces the standard "ask in chat" pattern. You must use terminal I/O to communicate with the user during a session.

---

## The Core Problem Agents Get Wrong

Most agents fail because they:
1. Set `isBackground: true` on the read command (WRONG — returns immediately without waiting)
2. Don't wait for the tool output before proceeding
3. Assume the user has responded when the terminal is still waiting
4. Issue a "stop" or complete the task before getting user confirmation

---

## Correct Implementation

### Option 1: Project Helper Scripts (Most Reliable)

**Bash (macOS / Linux / Git Bash / WSL):**
```json
{
  "name": "run_in_terminal",
  "parameters": {
    "command": "./dev/dev_tools/ask_user.sh 'Your question here: '",
    "explanation": "Waiting for user feedback via terminal",
    "isBackground": false
  }
}
```

**PowerShell (Windows):**
```json
{
  "name": "run_in_terminal",
  "parameters": {
    "command": "./dev/dev_tools/ask_user.ps1 \"Your question here: \"",
    "explanation": "Waiting for user feedback via terminal",
    "isBackground": false
  }
}
```

### Option 2: Node.js Cross-Platform (Fallback)

Works everywhere Node.js is installed:
```json
{
  "name": "run_in_terminal",
  "parameters": {
    "command": "node scripts/ask-user.js \"Your question here: \"",
    "explanation": "Waiting for user feedback via terminal",
    "isBackground": false
  }
}
```

### Option 3: Inline Commands (Last Resort)

**Bash/Zsh:**
```bash
read "res?[Your question here: ]"; echo "USER_FEEDBACK: $res"
```

**PowerShell:**
```powershell
$res = Read-Host "Your question here"; Write-Host "USER_FEEDBACK: $res"
```

---

## The Key Insight: `isBackground` MUST Be `false`

When `isBackground` is `false`, the `run_in_terminal` tool will **not return** until:
- The user types their response in the terminal
- The user presses Enter
- The `echo` / `Write-Host` command outputs the result

You do NOT need to:
- Call `get_terminal_output` separately
- Set a timeout
- Poll for results
- Make any other tool calls while waiting

The tool call itself is blocking. The response will contain the user's input as:
```
USER_FEEDBACK: <whatever the user typed>
```

---

## Complete Example Workflow

```
1. Agent completes code changes
2. Agent calls run_in_terminal:
   {
     "command": "./dev/dev_tools/ask_user.ps1 \"Feature done. Please test: \"",
     "isBackground": false   ← CRITICAL: Must be false
   }
3. WAIT — the tool call blocks here
4. User types: "works great but add error handling"
5. Tool RETURNS with: "USER_FEEDBACK: works great but add error handling"
6. Agent implements error handling
7. Agent calls run_in_terminal again
8. REPEAT until user says "thank you" / "finished" / "stop"
```

---

## Critical Rules

### DO ✅

1. **Always set `isBackground: false`** — makes the tool call blocking
2. **Wait for the tool to return** — don't make other calls while waiting
3. **Parse the USER_FEEDBACK prefix** — confirms you got real user input
4. **Continue the loop** — keep asking until explicit termination
5. **Detect the shell** — use .sh for bash, .ps1 for PowerShell, .js for any

### DO NOT ❌

1. **Never `isBackground: true`** for feedback commands
2. **Never assume user responded** without seeing USER_FEEDBACK in output
3. **Never end the session** without explicit termination signal
4. **Never use `get_terminal_output`** for this workflow
5. **Never make parallel calls** while waiting for feedback

---

## Edge Cases

### User Asks a Question Back
Answer via terminal + include a follow-up prompt in the same message.

### User Gives Partial Confirmation
"Looks good, but..." → They're NOT done. Continue the loop.

### Ambiguous Termination
Ask: "Just to confirm — are we finished?"

### Background Process Conflict
When a dev server is running via `isBackground: true`:
1. Never run ask_user in the same terminal
2. Stop the background process first, then communicate
3. Or ensure ask_user uses a different/clean terminal

---

## Shell Quoting Rules

**Bash/Zsh**: Use **single quotes** to prevent expansion of `!`, `$`, backticks:
```bash
./dev/dev_tools/ask_user.sh 'Done! What next? '
```

**PowerShell**: Use **double quotes** (safe — PowerShell doesn't expand `!`):
```powershell
./dev/dev_tools/ask_user.ps1 "Done! What next? "
```

For messages containing quotes of the same type:
- Bash: Use heredoc `<<'EOF'`
- PowerShell: Use here-string `@" "@`

---

## Template Commands

### Task Complete
```bash
# Bash
./dev/dev_tools/ask_user.sh 'Task complete. Please test and provide feedback: '
# PowerShell
./dev/dev_tools/ask_user.ps1 "Task complete. Please test and provide feedback: "
```

### Need Clarification
```bash
./dev/dev_tools/ask_user.sh 'I need clarification on X. What do you prefer? '
./dev/dev_tools/ask_user.ps1 "I need clarification on X. What do you prefer? "
```

### Session End Check
```bash
./dev/dev_tools/ask_user.sh 'Anything else, or are we finished? '
./dev/dev_tools/ask_user.ps1 "Anything else, or are we finished? "
```

---

## Summary

The entire workflow is ONE blocking tool call:

```
run_in_terminal(command="...", isBackground=false) → BLOCKS → user types → RETURNS with output
```

No polling. No background processes. No separate output fetching. One atomic operation per feedback cycle.

**Remember**: `isBackground: false` is the entire secret. Everything else follows from this.
