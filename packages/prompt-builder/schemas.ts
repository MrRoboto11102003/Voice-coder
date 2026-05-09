// Structured task JSON schema definitions for transcript-to-Codex conversion.

export const codexTaskSchema = {
  type: "object",
  additionalProperties: false,
  required: [
    "taskType",
    "language",
    "userGoal",
    "constraints",
    "codexPrompt",
    "riskLevel",
    "requiresConfirmation",
  ],
  properties: {
    taskType: {
      type: "string",
      enum: ["code_change", "question", "test", "review", "unknown"],
      description: "The kind of Codex task requested by the user.",
    },
    language: {
      type: "string",
      description: "The primary programming language requested by the user.",
    },
    userGoal: {
      type: "string",
      description: "A concise natural-language summary of the user's requested outcome.",
    },
    constraints: {
      type: "array",
      items: { type: "string" },
      description: "Specific requirements, limits, or preferences gathered during clarification.",
    },
    codexPrompt: {
      type: "string",
      description: "The complete prompt to pass to codex exec.",
    },
    riskLevel: {
      type: "string",
      enum: ["low", "medium", "high"],
      description: "Expected execution risk before Codex starts.",
    },
    requiresConfirmation: {
      type: "boolean",
      description: "Whether the wrapper should ask for user confirmation before running Codex.",
    },
  },
} as const;

export type CodexTask = {
  taskType: "code_change" | "question" | "test" | "review" | "unknown";
  language: string;
  userGoal: string;
  constraints: string[];
  codexPrompt: string;
  riskLevel: "low" | "medium" | "high";
  requiresConfirmation: boolean;
};
