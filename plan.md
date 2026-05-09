# Voice Coder Project Plan

## Goal

Build a local-network voice coding assistant. The desktop machine runs the server and Codex wrapper. A phone browser acts as the audio client. Gemini 2.5 native audio handles the spoken conversation and asks clarifying questions before execution. Gemini Flash-Lite turns the final transcript into a Codex-ready task prompt, then summarizes the finished work back into spoken feedback.

## Architecture

The phone connects to the desktop server over the local network. The server owns API keys, transcript storage, prompt generation, Codex execution, worktree creation, safety checks, and result summarization. The phone client only captures audio, plays audio, and presents lightweight task state.

The main subsystems are:

- `apps/client`: phone browser client for audio input/output.
- `apps/server`: local desktop server and task lifecycle coordinator.
- `packages/audio-session`: Gemini 2.5 native audio session and transcript capture.
- `packages/prompt-builder`: transcript-to-structured-task conversion with Gemini Flash-Lite.
- `packages/codex-runner`: isolated worktree creation, Codex execution, and safety checks.
- `packages/result-summary`: Codex result summarization and spoken feedback preparation.

## Conversation Lifecycle

1. The user opens the phone web app from the local network.
2. The phone streams microphone audio to the desktop server.
3. The server opens a Gemini 2.5 native audio session.
4. The user describes the coding task conversationally.
5. Gemini asks any clarifying questions needed before execution.
6. The user explicitly ends the conversation.
7. The server saves the transcript.
8. Gemini Flash-Lite converts the transcript into structured task data and a Codex prompt.
9. The wrapper creates a new git worktree for the task without switching the user's current branch.
10. Codex runs inside that worktree.
11. The wrapper captures Codex output, changed files, diffs, and test results.
12. Gemini Flash-Lite summarizes what happened.
13. Gemini audio resumes the conversation and tells the user the result.

## Codex Clarification Strategy

Codex may still ask for clarification after execution begins. In v1, the wrapper should treat this as a pause-and-rerun flow:

1. Detect that Codex needs clarification.
2. Stop or mark the current Codex run as awaiting user input.
3. Convert Codex's question into a concise spoken prompt.
4. Ask the user by voice through the phone client.
5. Save the user's clarification alongside the original transcript.
6. Start a new Codex run with the original prompt plus clarification context.

The wrapper should cap clarification loops so the system cannot get stuck in an indefinite back-and-forth.

## Safety Model

Codex must run only inside generated worktrees. The wrapper must never switch the user's active branch, automatically merge changes, or automatically push changes. The user reviews and merges manually outside the voice flow.

The wrapper should require explicit user confirmation before risky actions such as dependency installation, network access, file deletion, commits, pushes, database commands, or unusually large changes.

After every Codex run, the wrapper should verify that changed paths are inside the task worktree and summarize any risky or unexpected result before presenting it to the user.

## Initial Skeleton

This pass creates a lean Node/TypeScript-oriented skeleton with placeholder files only. The placeholders describe each component's responsibility but do not implement runtime behavior yet.

## Text-Only Demo

While audio is unavailable, use `demo/transcripts/fizzbuzz.md` as a sample transcript. The prompt-builder package targets `gemini-flash-3.1-lite` for converting that transcript into structured task data and a Codex-ready prompt. Copy `.env.example` to `.env` and add `GEMINI_API_KEY` before wiring the real Gemini request.

For the first Codex CLI test, `demo/structured/fizzbuzz-task.json` provides a hand-authored version of the structured output that Gemini Flash 3.1 Lite would normally produce. Run `scripts/run-fizzbuzz-codex-demo.ps1` to create a worktree under `C:\Users\adity\Coding\Agent testing` and execute Codex inside it.
