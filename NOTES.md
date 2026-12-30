# Notes

## What I chose and why

- **Flutter for the app, TypeScript for the backend.** It's what I work with, so I can explain it and change it live. The same code gives the Android app and a browser copy, so you don't need Flutter to try it.
- **SQLite for the data.** It's already inside Node, so there is nothing to install.
- **Save first, AI second.** The message is saved before the AI is called. If the AI is slow or down, nothing is lost. After a restart, it continues with the messages that were still waiting.
- **The AI only suggests.** It can't change a status or send anything. So the message that says "mark every message as done" can't do anything.
- **The AI answer is checked.** It has to have the right fields, be in the customer's language, and not have a price, a date or any number the customer didn't write. It can't promise free work either. If it's wrong twice, the app says so and the owner writes the reply.
- **Dangerous words don't wait for the AI.** Brakes, smoke, burning and so on, in both languages, go up with the urgent ones right away.
- **The owner always wins.** The owner's reply is saved separately, so the AI can't overwrite it.
- **Two free AI options.** Gemini is quick to set up. Gemma 4 runs on your own computer with no key. The customer's name is not sent to either.

## What I left out

- Login, payments and the app store, like you asked. Nothing is sent to the customer, the owner copies the reply.
- iPhone app. The same code can do it, but it has to be built on a Mac. The browser copy should work on iPhone, but it's not tested on a real one yet.
- Instant updates. The app checks every few seconds, and for one shop that's enough.
- Old messages of the same customer. "it broke again" would be easier to answer with them.

## What is not perfect

- The checks can't catch everything. The AI can still write "today" when the shop is full, so the app tells the owner to check the reply first.
- "My brakes are great, thanks" shows as urgent for a few seconds, until the AI reads it.
- There is no login, so anyone on the same Wi-Fi can open it.
- The Android app is installed on my phone and opens fine. On Windows, the firewall can block it from reaching the backend. The README says how to fix that.
- Gemma takes around 10 to 30 seconds per message on a computer without a graphics card.

## What I used AI for

- **In the app:** the category, the urgency, the summary and the suggested reply. The [answers to the ten messages](docs/sample-results.md) are from Gemma 4, not edited.
- **To build it:** I used Claude, an AI coding assistant. It wrote most of the code and the tests, reviewed and cleaned the code, and helped me write the README and these notes.

## With one more week

1. Give the AI the customer's old messages and the shop's real prices and opening hours, so the replies are more useful.
2. Collect 50 to 100 messages with the correct answers and test the AI on them after every change.
3. Add login, https and a notification for urgent messages.
