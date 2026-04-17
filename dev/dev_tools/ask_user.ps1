# Terminal feedback helper script for AI agent communication (PowerShell)
#
# Usage:
#   ./dev/dev_tools/ask_user.ps1 "Your prompt message here: "
#
# Output: USER_FEEDBACK: <user's response>
#
# This is the PowerShell equivalent of ask_user.sh.
# Use on Windows when PowerShell is the active terminal.

param(
    [Parameter(Position=0)]
    [string]$Message = "Awaiting input: "
)

$response = Read-Host -Prompt $Message
Write-Host "USER_FEEDBACK: $response"
