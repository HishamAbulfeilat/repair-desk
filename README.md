# Repair Desk

A small phone app for an invented bicycle repair shop. Customers write in Arabic and English. The app shows the owner what is urgent and prepares a reply to check, edit and copy.

This is an exercise. All the data is made up, and nothing is ever sent to a customer.

You can watch it working in two videos:

- [On my phone](docs/repair-desk-s20.mp4), a screen recording (2 min 53 s)
- [Demo with captions](docs/repair-desk-demo.mp4), which also shows what happens when the AI is down (2 min 33 s)

- **App:** Flutter, in Arabic and English, for Android and the browser
- **Backend:** TypeScript on Node.js, with a SQLite database
- **AI:** Google Gemini (free plan) or Gemma 4 on your own computer. The same code talks to both.

## Run it

It takes a few minutes. First install [Node.js](https://nodejs.org) (the LTS version; 22.18 is the oldest that works) and [Git](https://git-scm.com). That's all: the database is part of Node, and a built copy of the app is already in `backend/public`, so you don't need Flutter.

**1. Get the code**

```bash
git clone https://github.com/HishamAbulfeilat/repair-desk.git
cd repair-desk/backend
npm install
cp .env.example .env
```

On Windows, use `copy` in place of `cp`.

**2. Choose the AI**, by editing the file `backend/.env`:

- **Gemini, the quick way:** make a free key at <https://aistudio.google.com/apikey> and paste it after `AI_API_KEY=`.
- **Ollama, no key:** install [Ollama](https://ollama.com), run `ollama pull gemma4:e4b` (several GB, so it can take longer than ten minutes), then use Option B in the file: put a `#` in front of the Option A lines and remove it from the Option B lines.
- **No AI:** leave the file as it is. Messages are saved, dangerous words still go to the top, and the owner answers by hand.

**3. Add the ten sample messages and start:**

```bash
npm run seed
npm start
```

**4. Open <http://localhost:3000>.** The AI reads the messages one by one, and the page updates by itself. With Gemma on a computer without a graphics card, all ten took about three minutes.

If a message says "Not read by the AI", the terminal shows why, for example a missing key (error 400).

To start again from zero, stop the server, delete the folder `backend/data`, and run `npm run seed` again.

### On a phone

The phone and the computer must be on the same Wi-Fi. Find the computer's address (`ipconfig` on Windows, `ip addr` or `ifconfig` on Linux and Mac), for example `192.168.1.20`.

- **Browser:** open `http://192.168.1.20:3000`.
- **Android app:** install `repair-desk.apk` from the [Releases](https://github.com/HishamAbulfeilat/repair-desk/releases) page, tap **Server address**, and type the same address. The server icon at the top changes it later. The APK only works on 64-bit phones, which is almost all newer ones.

If the phone can't reach the server but `http://localhost:3000` opens on the computer, the firewall is probably blocking port 3000. On Windows, allow Node.js on private networks when it asks. If it doesn't ask, run this in a terminal opened as administrator:

```
netsh advfirewall firewall add rule name="Repair Desk" dir=in action=allow protocol=TCP localport=3000 remoteip=localsubnet
```

## Tests

```bash
cd backend && npm test      # no key and no internet needed
cd app && flutter test      # needs Flutter
```

The backend tests use the real API and a real database file. Only the AI is a stand-in, so a test can make it slow, broken or wrong:

1. A message goes from new to done, and is still there after a restart.
2. When the AI is slow, down or wrong (seven cases), the message is saved, the owner can work, and "Try again" works.
3. A message that gives orders changes nothing, even if the AI obeys it.
4. The most urgent message is first, and finished work is last.
5. Wrong input gets a clear error, and an empty message is accepted.

The three app tests check the switch to Arabic, typing the backend's address on a phone, and that the owner can finish a message when the AI failed.

## API

| Request | What it does |
| --- | --- |
| `GET /api/messages?status=new` | All messages, most urgent first. `status` is optional. |
| `GET /api/messages/:id` | One message |
| `POST /api/messages` | Adds a message: `{ "customer": "Lina", "text": "..." }` |
| `PATCH /api/messages/:id` | Changes `status` (`new`, `in_progress`, `done`), `reply` or `urgency` |
| `POST /api/messages/:id/retry-ai` | Asks the AI again after a failure |

Errors look like `{ "error": "status: Invalid option" }` with code 400, 404 or 500.

## Where things are

```
backend/src/server.ts   starts everything
backend/src/app.ts      the API, and the check of every input
backend/src/db.ts       the table and every SQL query
backend/src/triage.ts   saves a message first, then lets the AI read it
backend/src/ai.ts       the prompt, the call to the AI, and the check of its answer
app/lib/list_page.dart        the list
app/lib/message_page.dart     one message: urgency, reply, status
app/lib/new_message_page.dart adds a message
app/lib/api.dart              every call to the backend
app/lib/strings.dart          every text, in English and Arabic
```

After a change in the app, build the browser copy again with `./build-web.sh`.

More: [notes](NOTES.md) and [the AI's answers to the ten sample messages](docs/sample-results.md).
