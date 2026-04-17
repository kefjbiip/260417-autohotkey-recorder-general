#!/usr/bin/env node
// Cross-platform terminal feedback helper for AI agent communication
//
// Usage:
//   node scripts/ask-user.js "Your prompt message here: "
//
// Output: USER_FEEDBACK: <user's response>
//
// Works on Windows, macOS, and Linux wherever Node.js is installed.
// This is the universal fallback when bash/PowerShell-specific scripts aren't available.

const readline = require('readline');

const message = process.argv[2] || 'Awaiting input: ';

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

rl.question(message, (answer) => {
  console.log(`USER_FEEDBACK: ${answer}`);
  rl.close();
});
