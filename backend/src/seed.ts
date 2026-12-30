// Puts the ten sample messages in the database. Run it before "npm start"; the server then reads them.
import { readFileSync } from "node:fs";
import { databaseFile } from "./config.ts";
import { openStore } from "./db.ts";
import { saveMessage } from "./triage.ts";

const store = openStore(databaseFile);

if (store.list().length > 0) {
  console.log("The database already has messages, so nothing was added.");
} else {
  const { messages } = JSON.parse(readFileSync("messages.json", "utf8"));
  for (const { customer, text, received_at } of messages) {
    saveMessage(store, { customer, text, received_at: new Date(received_at).toISOString() });
  }
  console.log(`Added ${messages.length} sample messages.`);
}
store.close();
