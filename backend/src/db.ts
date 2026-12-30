// The database: one SQLite file with one table. SQLite is built into Node, so there is nothing to install.
import { mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { DatabaseSync } from "node:sqlite";

export const STATUSES = ["new", "in_progress", "done"] as const;
export const URGENCIES = ["low", "normal", "high"] as const;
export const CATEGORIES = ["repair", "price", "sales", "complaint", "thanks", "other"] as const;

// pending: waiting for the AI.  done: checked AI answer saved.
// failed: the AI was down, slow or wrong.  skipped: nothing to read (empty message).
const AI_STATUSES = ["pending", "done", "failed", "skipped"] as const;

type Status = (typeof STATUSES)[number];
type Urgency = (typeof URGENCIES)[number];
type Category = (typeof CATEGORIES)[number];
type AiStatus = (typeof AI_STATUSES)[number];

export type Triage = {
  category: Category;
  urgency: Urgency;
  summary_en: string;
  summary_ar: string;
  suggested_reply: string;
};

export type Message = Triage & {
  id: number;
  customer: string;
  text: string;
  received_at: string;
  status: Status;
  ai_status: AiStatus;
  ai_error: string | null;
  owner_urgency: Urgency | null; // set only when the owner disagrees with the AI
  reply: string | null; // the owner's own text; null means "not edited yet"
};

type NewMessage = Pick<Message, "customer" | "text" | "received_at" | "ai_status"> & Triage;
type OwnerChanges = Partial<Pick<Message, "status" | "reply" | "owner_urgency">>;

const oneOf = (values: readonly string[]) => `IN (${values.map((value) => `'${value}'`).join(", ")})`;

// The database checks the same lists again, so even a bug in our code can't save a wrong value.
const SCHEMA = `
  CREATE TABLE IF NOT EXISTS messages (
    id              INTEGER PRIMARY KEY,
    customer        TEXT NOT NULL,
    text            TEXT NOT NULL,
    received_at     TEXT NOT NULL,
    status          TEXT NOT NULL DEFAULT 'new' CHECK (status ${oneOf(STATUSES)}),
    ai_status       TEXT NOT NULL CHECK (ai_status ${oneOf(AI_STATUSES)}),
    ai_error        TEXT,
    category        TEXT NOT NULL CHECK (category ${oneOf(CATEGORIES)}),
    urgency         TEXT NOT NULL CHECK (urgency ${oneOf(URGENCIES)}),
    summary_en      TEXT NOT NULL,
    summary_ar      TEXT NOT NULL,
    suggested_reply TEXT NOT NULL,
    owner_urgency   TEXT CHECK (owner_urgency ${oneOf(URGENCIES)}),
    reply           TEXT
  ) STRICT;
`;

// Open work first, then the most urgent, then whoever has waited longest.
const MOST_URGENT_FIRST = `
  ORDER BY
    status = 'done',
    CASE COALESCE(owner_urgency, urgency) WHEN 'high' THEN 0 WHEN 'normal' THEN 1 ELSE 2 END,
    received_at,
    id
`;

export type Store = ReturnType<typeof openStore>;

export function openStore(file: string) {
  if (file !== ":memory:") mkdirSync(dirname(file), { recursive: true });
  const db = new DatabaseSync(file);
  db.exec("PRAGMA journal_mode = WAL");
  db.exec(SCHEMA);

  function get(id: number): Message | undefined {
    return db.prepare("SELECT * FROM messages WHERE id = ?").get(id) as Message | undefined;
  }

  return {
    get,

    list(status?: Status): Message[] {
      const where = status ? "WHERE status = ?" : "";
      const values = status ? [status] : [];
      return db.prepare(`SELECT * FROM messages ${where} ${MOST_URGENT_FIRST}`).all(...values) as Message[];
    },

    add(message: NewMessage): Message {
      const result = db
        .prepare(
          `INSERT INTO messages
             (customer, text, received_at, ai_status, category, urgency, summary_en, summary_ar, suggested_reply)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        )
        .run(
          message.customer,
          message.text,
          message.received_at,
          message.ai_status,
          message.category,
          message.urgency,
          message.summary_en,
          message.summary_ar,
          message.suggested_reply,
        );
      return get(Number(result.lastInsertRowid))!;
    },

    // Only the owner's columns. COALESCE keeps the old value when a field was not sent.
    saveOwnerChanges(id: number, changes: OwnerChanges): Message | undefined {
      db.prepare(
        `UPDATE messages
         SET status = COALESCE(?, status), reply = COALESCE(?, reply), owner_urgency = COALESCE(?, owner_urgency)
         WHERE id = ?`,
      ).run(changes.status ?? null, changes.reply ?? null, changes.owner_urgency ?? null, id);
      return get(id);
    },

    // Only the AI's columns, so a late AI answer can never overwrite the owner's work.
    saveTriage(id: number, triage: Triage) {
      db.prepare(
        `UPDATE messages
         SET ai_status = 'done', ai_error = NULL,
             category = ?, urgency = ?, summary_en = ?, summary_ar = ?, suggested_reply = ?
         WHERE id = ?`,
      ).run(triage.category, triage.urgency, triage.summary_en, triage.summary_ar, triage.suggested_reply, id);
    },

    setAiFailed(id: number, error: string) {
      db.prepare("UPDATE messages SET ai_status = 'failed', ai_error = ? WHERE id = ?").run(error, id);
    },

    setAiPending(id: number) {
      db.prepare("UPDATE messages SET ai_status = 'pending', ai_error = NULL WHERE id = ?").run(id);
    },

    // Possible dangers are read first.
    nextPending(): Message | undefined {
      return db
        .prepare("SELECT * FROM messages WHERE ai_status = 'pending' ORDER BY urgency = 'high' DESC, id LIMIT 1")
        .get() as Message | undefined;
    },

    close() {
      db.close();
    },
  };
}
