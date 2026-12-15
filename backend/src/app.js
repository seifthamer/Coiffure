const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const morgan = require('morgan');
const mongoose = require('mongoose');
const env = require('./config/env');
const { errorHandler } = require('./middleware/errorHandler');
const { globalLimiter } = require('./middleware/rateLimit');
const authRoutes = require('./routes/auth');
const publicRoutes = require('./routes/public');
const meRoutes = require('./routes/me');
const adminRoutes = require('./routes/admin');
const chatRoutes = require('./routes/chat');
const { fail, ok } = require('./utils/http');
const pkg = require('../package.json');

function isLocalDevOrigin(origin) {
  if (env.isProd || !origin) return false;
  try {
    const url = new URL(origin);
    const local = url.hostname === 'localhost' || url.hostname === '127.0.0.1';
    return local && (url.protocol === 'http:' || url.protocol === 'https:');
  } catch {
    return false;
  }
}

function corsOptions() {
  const listed = Array.isArray(env.corsOrigins) ? env.corsOrigins : [];
  // A wildcard is a development convenience. Production stays limited to the listed domains.
  const allowAny = !env.isProd && env.corsOrigins === '*';
  return {
    origin(origin, callback) {
      if (!origin || allowAny || listed.includes(origin) || isLocalDevOrigin(origin)) {
        callback(null, true);
        return;
      }
      callback(null, false);
    },
    methods: ['GET', 'HEAD', 'PUT', 'PATCH', 'POST', 'DELETE'],
    allowedHeaders: ['Accept', 'Authorization', 'Content-Type', 'ngrok-skip-browser-warning'],
    maxAge: 600,
  };
}

function createApp() {
  const app = express();
  app.set('trust proxy', 1);
  app.disable('x-powered-by');
  app.use(helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
  }));
  app.use(cors(corsOptions()));
  app.use(express.json({ limit: '100kb' }));
  if (!env.isProd) {
    app.use(morgan('dev'));
  }

  app.get('/api/health', (req, res) => {
    const db = mongoose.connection.readyState === 1 ? 'connected' : 'disconnected';
    res.json(ok({
      status: 'up',
      db,
      time: new Date().toISOString(),
    }));
  });

  app.get('/json/version', (req, res) => {
    res.json(ok({
      name: pkg.name,
      version: pkg.version,
    }));
  });

  // Mounted before the global limiter: chat polling has its own limiter.
  app.use('/api/chat', chatRoutes);

  app.use(globalLimiter);

  app.get('/health', (req, res) => {
    res.json({ ok: true, data: { service: 'super-barber-api' }, error: null });
  });

  app.use('/api/auth', authRoutes);
  app.use('/api/public', publicRoutes);
  app.use('/api/me', meRoutes);
  app.use('/api/admin', adminRoutes);

  app.use((req, res) => {
    res.status(404).json(fail('NOT_FOUND', 'Route not found'));
  });
  app.use(errorHandler);
  return app;
}

module.exports = { createApp, corsOptions };
