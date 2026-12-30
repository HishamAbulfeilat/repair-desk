# Notes

## What I chose, and why

- **Flutter and TypeScript.** The tools I said I work with. One Flutter codebase gives the Android app and a browser copy, so you can try it without installing Flutter.
- **SQLite, built into Node.** Real SQL in one file that survives a restart, with nothing to install.
- **Save first, AI second.** A message is saved before the AI is called. The database is also the queue: `pending` messages wait for the AI, and the work continues after a restart.
- **The AI only suggests.** It can't change a status, send anything or see other messages, so "mark every message as done" has nothing to act on.
- **Its answer is checked.** Right fields, allowed values, the customer's language, no number the customer didn't write (so no invented price or date), nothing promised free. A bad answer gets one more try. After that it is dropped, and the message shows "not read by the AI".
- **Danger doesn't wait.** Words like brakes, smoke or burning, in both languages, put a message near the top before the AI answers, or if it never does.
- **The owner's work is safe.** The AI's reply and the owner's reply are in separate columns, so a late AI answer can't overwrite an edit.
- **Two AIs, one request format.** Gemini is quick to set up. Gemma 4 on Ollama is private and needs no key. The customer's name is never sent.

## What I left out

- Login, payments and store release, as the test asked. Also really sending a reply: the owner copies it.
- An iPhone build, which needs a Mac. The browser copy is there for iPhones, not yet tried on a real one.
- Live updates through a socket. The app asks again every few seconds, which is enough for one shop.
- A customer's earlier messages. "it broke again" would be easier to answer with them.

## Weak points I know about

- The checks can't catch everything. A reply can still say "today" when the shop is full, so the app asks the owner to read it first.
- "My brakes are great, thanks" starts as urgent until the AI corrects it.
- Anyone on the same Wi-Fi can open the app, because there is no login.
- Without a graphics card, Gemma needs 10 to 30 seconds for each message.

## What I used AI for

- **Inside the app:** category, urgency, summary and suggested reply. The [answers to the ten messages](docs/sample-results.md) come from Gemma 4 (E4B) on a local computer.
- **To build it:** Claude, an AI coding assistant, wrote most of the code, the tests and the first version of these documents, from the test's requirements.

## With one more week

1. Give the AI the customer's earlier messages, and the shop's real prices and opening hours.
2. Collect 50 to 100 messages with the right answers written by a person, and run them after every prompt change.
3. Add login, https and a notification for urgent messages.
