// Gemini Flash 3.1 Lite transcript-to-Codex prompt conversion.

import { codexTaskSchema, type CodexTask } from "./schemas";

export const FLASH_LITE_MODEL = process.env.GEMINI_PROMPT_MODEL ?? "gemini-flash-3.1-lite";

export function buildTranscriptToCodexPrompt(transcript: string): string {
  return [
    "Convert this voice-coding transcript into a structured Codex task.",
    "Preserve concrete requirements from the user's answers.",
    "If the transcript is ambiguous, set taskType to unknown and explain the missing information in codexPrompt.",
    "Return only JSON that matches the provided schema.",
    "",
    "Schema:",
    JSON.stringify(codexTaskSchema, null, 2),
    "",
    "Transcript:",
    transcript,
  ].join("\n");
}

export async function generateCodexTaskFromTranscript(transcript: string): Promise<CodexTask> {
  const apiKey = process.env.GEMINI_API_KEY;

  if (!apiKey) {
    throw new Error("GEMINI_API_KEY is not set. Copy .env.example to .env and add your key.");
  }

  // TODO: Install and wire @google/genai, then call FLASH_LITE_MODEL with response JSON schema.
  // The intended model for this step is gemini-flash-3.1-lite.
  throw new Error(
    `Gemini call not implemented yet. Build prompt with buildTranscriptToCodexPrompt() and send it to ${FLASH_LITE_MODEL}.`,
  );
}
