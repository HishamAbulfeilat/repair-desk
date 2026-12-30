// All settings come from the environment (or backend/.env), so no key is ever in the code.

export type AiConfig = {
  baseUrl: string;
  model: string;
  apiKey: string;
  reasoningEffort: string;
  timeoutMs: number;
  retryWaitMs: number;
};

const env = process.env;

export const port = Number(env.PORT ?? 3000);
export const databaseFile = env.DATABASE_FILE ?? "data/repair-desk.db";

export const aiConfig: AiConfig = {
  baseUrl: env.AI_BASE_URL ?? "",
  model: env.AI_MODEL ?? "",
  apiKey: env.AI_API_KEY ?? "",
  reasoningEffort: env.AI_REASONING_EFFORT ?? "",
  timeoutMs: Number(env.AI_TIMEOUT_MS ?? 30_000),
  retryWaitMs: Number(env.AI_RETRY_WAIT_MS ?? 3_000),
};
