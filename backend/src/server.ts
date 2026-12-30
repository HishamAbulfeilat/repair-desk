import { aiConfig, databaseFile, port } from "./config.ts";
import { createApp } from "./app.ts";
import { openStore } from "./db.ts";

const { app, aiWorker } = createApp(openStore(databaseFile), aiConfig);

app.listen(port, () => {
  console.log(`Repair Desk is running: http://localhost:${port}`);
  console.log(aiConfig.baseUrl ? `AI model: ${aiConfig.model}` : "AI model: none (see .env.example)");
  void aiWorker.start(); // read whatever was still waiting when the server last stopped
});
