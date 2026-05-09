# Testing Setup

## Required Local Tools

Install Codex CLI once on the desktop machine, not separately inside every project. The voice-coder wrapper should call the same `codex` binary from each target repo or generated worktree.

Also install Node.js for the local server and TypeScript tooling once the runnable app exists.

## Gemini Setup

Copy `.env.example` to `.env` and replace `GEMINI_API_KEY` with your real Gemini API key.

The prompt-generation model is configured as:

```text
GEMINI_PROMPT_MODEL=gemini-flash-3.1-lite
```

## Test Repository

Create a disposable repo for Codex runs. Do not test the first execution against an important project.

Suggested path:

```text
C:\tmp\voice-coder-test-repo
```

Suggested contents:

```text
README.md
package.json
src/
```

The first real end-to-end test should ask for a tiny change, such as adding a TypeScript FizzBuzz script.

## First Text-Only Test

Use `demo/transcripts/fizzbuzz.md` as the transcript input while audio is unavailable.

For the first no-Gemini test, use `demo/structured/fizzbuzz-task.json` as the hand-authored structured output that Gemini Flash 3.1 Lite would normally produce.

Expected flow:

1. Load the demo transcript.
2. Generate a structured Codex task with Gemini Flash 3.1 Lite.
3. Create a new worktree from the disposable test repo.
4. Run Codex inside that worktree.
5. Verify the generated diff manually.
6. Delete the worktree when done.

Temporary command for the hand-authored structured output path:

```powershell
.\scripts\run-fizzbuzz-codex-demo.ps1
```

The script refuses to use repos or worktrees outside:

```text
C:\Users\adity\Coding\Agent testing
```

The script also sets `CODEX_HOME` to:

```text
C:\Users\adity\Coding\Agent testing\voice-coder-codex-home
```

This keeps Codex session/cache files inside the allowed testing folder. If Codex reports that it is not authenticated from that home, authenticate Codex with `CODEX_HOME` set to that folder, then rerun the script.

## Codex Clarification Test

Later, create a transcript that leaves out the language or iteration count.

Expected behavior:

1. Gemini should request clarification before Codex runs.
2. If Codex still asks for clarification during execution, the wrapper should pause.
3. The phone client should ask the user the clarification by voice.
4. A new Codex run should start with the clarification appended.
