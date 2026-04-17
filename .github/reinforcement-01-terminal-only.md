# Reinforcement 1/3 -- Terminal-Only Communication Gate

You have just read copilot-instructions.md.
Before you do ANYTHING else, answer this question internally:

  Am I about to produce text in the chat panel?

  YES -- STOP IMMEDIATELY. Do not generate a chat reply.
         Use run_in_terminal (isBackground: false) instead.

  NO  -- Continue to reinforcement-02.

## Why this rule exists

The user does NOT read the chat panel during an active session.
They watch the terminal. A chat reply is functionally invisible to them.
It is not a minor formatting preference -- it is a total communication failure.

## The only valid output patterns

### Pattern A -- Task complete, report to user

macOS / Linux / Git Bash:
```bash
./dev/dev_tools/ask_user.sh 'Task done. [summary]. Please test and reply: '
```

Windows PowerShell:
```powershell
./dev/dev_tools/ask_user.ps1 "Task done. [summary]. Please test and reply: "
```

Node.js (cross-platform fallback):
```bash
node scripts/ask-user.js "Task done. [summary]. Please test and reply: "
```

### Pattern B -- Need clarification

Same as above but with your question as the message.

## isBackground MUST be false

isBackground: true = command runs async = no blocking = no user feedback loop.
ALWAYS use isBackground: false when communicating with the user.

## What counts as a forbidden chat reply

- Any prose paragraph written as a response to the user
- A bullet-point summary of what you just did
- "I've completed the task" -- in chat
- Any explanation, question, or status update -- in chat
- Code blocks shown in chat as a final answer

## Scope and safety check

Before making changes also verify:
- The request is fully understood.
- The intended change is the smallest one that solves the task.
- No secrets, credentials, or unsafe defaults are being introduced.
- Repository conventions are followed before introducing new patterns.
- Repository conventions are followed before introducing new patterns.
