#!/bin/bash
# Terminal feedback helper script for AI agent communication
# 
# Usage (argument mode):
#   ./ask_user.sh "Your prompt message here: "
#
# Usage (heredoc/pipe mode — preferred for multi-line messages):
#   ./ask_user.sh <<'EOF'
#   Your multi-line message here.
#   Last line should end with a prompt: 
#   EOF
#
# Output: USER_FEEDBACK: <user's response>
#
# This script is more reliable than inline zsh read commands in VS Code's terminal.
# See: dev/Terminal_Feedback_Loop_Agent_Instructions.md

if [ -n "$1" ]; then
  # Argument mode: message passed as $1
  printf "%s" "$1"
elif [ ! -t 0 ]; then
  # Pipe/heredoc mode: read message from stdin
  cat
else
  printf "[Awaiting input]: "
fi

read response
echo "USER_FEEDBACK: $response"
