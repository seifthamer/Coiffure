const env = require('./config/env');
const { connectDb } = require('./config/db');
const { createApp } = require('./app');

async function main() {
  await connectDb();
  const app = createApp();
  app.listen(env.port, () => {
    console.log(`Super Barber API listening on http://localhost:${env.port}`);
  });
}

main().catch((err) => {
  console.error('Failed to start server');
  console.error(err);
  process.exit(1);
});
