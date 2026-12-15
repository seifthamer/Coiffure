const { Server } = require('socket.io');
const User = require('../models/User');
const { verifyAccess } = require('../utils/tokens');

let io = null;

function userRoom(userId) {
  return `user:${String(userId)}`;
}

function authError(code) {
  const err = new Error(code);
  err.data = { code };
  return err;
}

async function authenticate(socket, next) {
  try {
    const token = socket.handshake.auth?.token;
    if (typeof token !== 'string' || !token) return next(authError('UNAUTHORIZED'));
    let payload;
    try {
      payload = verifyAccess(token);
    } catch {
      return next(authError('UNAUTHORIZED'));
    }
    const user = await User.findById(payload.sub).select('role status fullName phone');
    if (!user || user.status !== 'active' || user.role !== payload.role) {
      return next(authError('UNAUTHORIZED'));
    }
    socket.data.user = user;
    return next();
  } catch (err) {
    return next(err);
  }
}

function attachRealtime(httpServer, cors) {
  io = new Server(httpServer, {
    path: '/socket.io',
    cors,
    serveClient: false,
  });
  io.use(authenticate);
  io.on('connection', (socket) => {
    socket.join(userRoom(socket.data.user._id));
  });
  return io;
}

/** Sends an event to every open connection of the given users. */
function emitToUsers(userIds, event, payload) {
  if (!io) return;
  const rooms = [...new Set(userIds.filter(Boolean).map(userRoom))];
  if (rooms.length) io.to(rooms).emit(event, payload);
}

module.exports = { attachRealtime, emitToUsers };
