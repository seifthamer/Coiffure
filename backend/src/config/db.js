const dns = require('dns');
const mongoose = require('mongoose');
const env = require('./env');

function redact(value) {
  return String(value || '').replace(/\/\/([^/\s@]+)@/g, '//***@');
}

function isLoopbackDns(server) {
  const host = String(server)
    .replace(/:\d+$/, '')
    .replace(/^\[|\]$/g, '');
  return host === '127.0.0.1' || host === '::1' || host === 'localhost';
}

// mongodb+srv uses c-ares (dns.resolveSrv), not the OS resolver. On Windows that
// resolver is often stuck on 127.0.0.1 while nothing is listening, so SRV lookups
// fail with ECONNREFUSED even though nslookup still works.
function useReachableDns() {
  const servers = dns.getServers();
  if (!servers.length || !servers.every(isLoopbackDns)) return;
  dns.setServers(['8.8.8.8', '1.1.1.1']);
  console.log('DNS resolver was loopback-only; using 8.8.8.8 and 1.1.1.1 for MongoDB.');
}

async function connectDb() {
  const uri = String(env.mongoUri || process.env.MONGODB_URI || '').trim();
  if (!uri) {
    console.error('MONGODB_URI is missing. Set it in backend/.env (see .env.example).');
    console.error('Use a mongodb:// or mongodb+srv:// connection string.');
    process.exit(1);
  }

  mongoose.set('strictQuery', true);
  useReachableDns();
  try {
    await mongoose.connect(uri, { serverSelectionTimeoutMS: 10000 });
    console.log('MongoDB connected');
  } catch (err) {
    console.error('MongoDB connection failed.');
    console.error(redact(err && err.message ? err.message : err));
    process.exit(1);
  }

  require('../models');
  try {
    await Promise.all(
      mongoose.modelNames().map((name) => mongoose.model(name).createIndexes()),
    );
    console.log('MongoDB indexes ready');
  } catch (err) {
    console.error('MongoDB index build failed.');
    console.error(redact(err && err.message ? err.message : err));
    process.exit(1);
  }

  return mongoose.connection;
}

module.exports = { connectDb };
