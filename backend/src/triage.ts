// Decides what happens to a message: save it first, then let the AI read it in the background.
import { askAi, describe } from "./ai.ts";
import type { AiConfig } from "./config.ts";
import type { Message, Store, Triage } from "./db.ts";

// Used before the AI answers, and kept if it never does, so that a danger is never at the bottom of the list.
const DANGER_WORDS =
  /brake|steering|smoke|burn|fire|crash|accident|فرامل|بريك|دخان|حريق|محروق|ريحة حرق|حادث/i;

const NOT_READ_YET: Triage = {
  category: "other",
  urgency: "normal",
  summary_en: "",
  summary_ar: "",
  suggested_reply: "",
};

// We don't know the customer's language here, so the reply has both.
const EMPTY_MESSAGE: Triage = {
  category: "other",
  urgency: "low",
  summary_en: "Empty message. Ask the customer what they need.",
  summary_ar: "رسالة فارغة. اسأل الزبون عن طلبه.",
  suggested_reply:
    "مرحبا، وصلتنا رسالتك فاضية. كيف منقدر نساعدك بدراجتك؟\nHi, your message arrived empty. How can we help with your bicycle?",
};

// Saves the message right away. No AI is needed for this, so it can't be lost.
export function saveMessage(store: Store, input: Pick<Message, "customer" | "text" | "received_at">): Message {
  if (input.text.trim() === "") return store.add({ ...input, ...EMPTY_MESSAGE, ai_status: "skipped" });

  const urgency = DANGER_WORDS.test(input.text) ? "high" : "normal";
  return store.add({ ...input, ...NOT_READ_YET, urgency, ai_status: "pending" });
}

// The database is the queue: every message with ai_status 'pending' is waiting for the AI.
// One at a time, which keeps a free AI plan or a small computer happy.
export function createAiWorker(store: Store, config: AiConfig) {
  let running: Promise<void> | null = null;

  async function readPending() {
    for (let message = store.nextPending(); message; message = store.nextPending()) {
      try {
        store.saveTriage(message.id, await askAi(message.text, config));
      } catch (error) {
        const reason = describe(error);
        console.error(`Message ${message.id}: ${reason}`);
        store.setAiFailed(message.id, reason);
      }
    }
  }

  return {
    // Starts the loop unless it is already running. The server also calls this when it starts,
    // so a restart in the middle of the work loses nothing.
    start(): Promise<void> {
      running ??= readPending().finally(() => (running = null));
      return running;
    },
  };
}
