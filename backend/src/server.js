const env = require('./config/env');
const { connectDb } = require('./config/db');
const http = require('http');
const { createApp, corsOptions } = require('./app');
const { attachRealtime } = require('./realtime/io');
const { getMessaging } = require('./services/pushService');

async function main() {
  await connectDb();
  const app = createApp();
  const server = http.createServer(app);
  attachRealtime(server, corsOptions());
  getMessaging();
  server.listen(env.port, () => {
    console.log(`Super Barber API listening on http://localhost:${env.port}`);
  });
}

main().catch((err) => {
  console.error('Failed to start server');
  console.error(err);
  process.exit(1);
});
