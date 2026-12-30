# Notes

## What I chose, and why

- **Flutter and TypeScript.** These are the tools I said I work with. One Flutter codebase gives the Android app and a browser copy, so a reviewer can try it without installing Flutter.
- **SQLite, built into Node.** One file, real SQL, and data that survives a restart, with nothing to install.
- **Save first, AI second.** A message is saved before any AI is called, and the app gets its answer at once. The database is also the queue: a message marked `pending` waits for the AI. If the server stops in the middle, it continues at the next start.
- **The AI only suggests.** It can't change a status, send anything or see other messages. So "mark every message as done" has nothing to act on.
- **The AI's answer is checked.** It must have the right fields and allowed values, be in the customer's language, contain no number the customer didn't write (so no invented price or date), and promise nothing free. A bad answer gets one more try. After that the message is marked "not read by the AI", and the bad text is never shown.
- **Danger doesn't wait for the AI.** A short list of words (brakes, smoke, burning, in both languages) puts a message at the top right away. If the AI never answers, it stays there.
- **The owner's work is safe.** The AI's reply and the owner's reply are in separate columns. A late AI answer can't overwrite what the owner wrote.
- **One request format for two AIs.** Gemini is quick to set up. Gemma 4 with Ollama is private and needs no key. Only `.env` changes. The customer's name is never sent to the AI.

## What I left out

- Login, payments and store release, as the test asked.
- Really sending a reply. The owner copies it.
- Live updates through a socket. The app asks again every few seconds, which is enough for one shop.
- An iPhone build. The same Flutter code can make one, but it needs a Mac. The browser copy is there for iPhones; I haven't tried it on a real one.
- Message history per customer. "it broke again" would be easier to answer with it.
- Pages in the list. It loads every message, which is fine for hundreds and not for many thousands.

## Weak points I know about

- The check can't catch everything. A reply can still say "today" when the shop is full, so the app tells the owner to read it before using it.
- The danger words are a simple list. "My brakes are great, thanks" starts as urgent until the AI corrects it.
- Anyone on the same Wi-Fi can open the app, because there is no login. The Android app uses plain http for the same local setup.
- On a normal computer without a graphics card, Gemma needs 10 to 30 seconds for each message.

## What I used AI for

- **Inside the app:** category, urgency, summary in two languages and the suggested reply. The answers in [docs/sample-results.md](docs/sample-results.md) come from Gemma 4 (E4B) on a local computer.
- **To build it:** Claude, an AI coding assistant, wrote most of the code, the tests and the first version of these documents, from the test's requirements.

## With one more week

1. Show the customer's earlier messages, and give them to the AI.
2. Let the owner save prices and opening hours, so the reply can use real facts.
3. Keep the owner's edits, and use them to measure and improve the prompt.
4. Try 50 to 100 more messages in both languages, with the right answer written by a person, and run them after every prompt change.
5. Add login, https and a notification for urgent messages.
