// The HTTP API. Every input is checked here before it reaches the database.
import express, { type ErrorRequestHandler } from "express";
import * as z from "zod";
import type { AiConfig } from "./config.ts";
import { STATUSES, URGENCIES, type Message, type Store } from "./db.ts";
import { createAiWorker, saveMessage } from "./triage.ts";

const MessageInput = z.strictObject({
  customer: z.string().trim().min(1).max(100),
  text: z.string().max(4000), // an empty text is allowed: customers do send them
  received_at: z.iso.datetime({ offset: true }).optional(),
});

const OwnerInput = z
  .strictObject({
    status: z.enum(STATUSES),
    urgency: z.enum(URGENCIES),
    reply: z.string().max(4000),
  })
  .partial()
  .refine((changes) => Object.keys(changes).length > 0, "Send at least one of: status, urgency, reply");

const ListQuery = z.object({ status: z.enum(STATUSES).optional() });
const IdParam = z.object({ id: z.coerce.number().int().positive() });

class NotFound extends Error {}

// What the app sees: the owner's choice when there is one, otherwise the AI's.
function toJson({ owner_urgency, urgency, reply, ...message }: Message) {
  return {
    ...message,
    urgency: owner_urgency ?? urgency,
    reply: reply ?? message.suggested_reply,
    reply_edited: reply !== null,
  };
}

export function createApp(store: Store, aiConfig: AiConfig) {
  const aiWorker = createAiWorker(store, aiConfig);
  const app = express();
  app.use(express.json({ limit: "50kb" }));
  app.use(express.static("public")); // the phone app, built for the browser

  function find(id: number): Message {
    const message = store.get(id);
    if (!message) throw new NotFound();
    return message;
  }

  app.get("/api/messages", (req, res) => {
    const { status } = ListQuery.parse(req.query);
    res.json({ messages: store.list(status).map(toJson) });
  });

  app.get("/api/messages/:id", (req, res) => {
    const { id } = IdParam.parse(req.params);
    res.json(toJson(find(id)));
  });

  // Answers as soon as the message is saved. It does not wait for the AI.
  app.post("/api/messages", (req, res) => {
    const input = MessageInput.parse(req.body);
    const received_at = new Date(input.received_at ?? Date.now()).toISOString();
    const message = saveMessage(store, { ...input, received_at });
    void aiWorker.start();
    res.status(201).json(toJson(message));
  });

  app.patch("/api/messages/:id", (req, res) => {
    const { id } = IdParam.parse(req.params);
    const { status, reply, urgency } = OwnerInput.parse(req.body);
    find(id);
    res.json(toJson(store.saveOwnerChanges(id, { status, reply, owner_urgency: urgency })!));
  });

  app.post("/api/messages/:id/retry-ai", (req, res) => {
    const { id } = IdParam.parse(req.params);
    if (find(id).ai_status === "failed") {
      store.setAiPending(id);
      void aiWorker.start();
    }
    res.status(202).json(toJson(find(id)));
  });

  app.use("/api", () => {
    throw new NotFound();
  });

  const onError: ErrorRequestHandler = (error, _req, res, _next) => {
    if (error instanceof z.ZodError) {
      const problems = error.issues.map((issue) => `${issue.path.join(".") || "body"}: ${issue.message}`);
      res.status(400).json({ error: problems.join("; ") });
    } else if (error instanceof NotFound) {
      res.status(404).json({ error: "Not found" });
    } else if (error.status >= 400 && error.status < 500) {
      res.status(error.status).json({ error: "The request could not be read" }); // bad JSON, body too large
    } else {
      console.error(error);
      res.status(500).json({ error: "Something went wrong on the server" });
    }
  };
  app.use(onError);

  return { app, aiWorker };
}
