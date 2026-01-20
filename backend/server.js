const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
require('dotenv').config();

const roomHandler = require('./handlers/room_handler');
const messageHandler = require('./handlers/message_handler');

// Initialize Express app
const app = express();
const server = http.createServer(app);

// Configure CORS
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  methods: ['GET', 'POST']
}));

// Lightweight Content Security Policy to allow app scripts/styles and Socket.IO
app.use((req, res, next) => {
  res.setHeader('Content-Security-Policy', [
    "default-src 'self'",
    "connect-src 'self' https://hush-ftq7.onrender.com wss://hush-ftq7.onrender.com",
    "script-src 'self' 'unsafe-inline' blob:",
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data:",
    "font-src 'self' data:",
    "object-src 'none'",
    "frame-ancestors 'none'",
    "base-uri 'self'"
  ].join('; '));
  next();
});

app.use(express.json());

// Initialize Socket.IO
const io = new Server(server, {
  cors: {
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST']
  },
  transports: ['websocket', 'polling']
});

// In-memory storage
const users = new Map(); // userId -> { socketId, alias, roomId, joinedAt }
const rooms = new Map(); // roomId -> { name, users: Set, createdAt, isPublic }
const waitingQueue = []; // Users waiting for random match

// Initialize public rooms
const publicRooms = ['quiet', 'tech', 'music', 'night'];
publicRooms.forEach(roomId => {
  rooms.set(roomId, {
    name: roomId.charAt(0).toUpperCase() + roomId.slice(1),
    users: new Set(),
    createdAt: new Date(),
    isPublic: true
  });
});

console.log('✅ Initialized public rooms:', publicRooms);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    users: users.size,
    rooms: rooms.size,
    uptime: process.uptime()
  });
});

// Socket.IO connection handler
io.on('connection', (socket) => {
  console.log(`🔌 Client connected: ${socket.id}`);

  // Emit online count to all clients
  const broadcastOnlineCount = () => {
    io.emit('online_count', { count: users.size });
  };

  // Join event - user enters the app
  socket.on('join', (data) => {
    const { userId, alias } = data;

    if (!userId || !alias) {
      socket.emit('error', { message: 'Invalid join data' });
      return;
    }

    users.set(userId, {
      socketId: socket.id,
      alias: alias,
      roomId: null,
      joinedAt: new Date()
    });

    console.log(`👤 User joined: ${alias} (${userId})`);
    broadcastOnlineCount();
  });

  // Find random match
  socket.on('find_random', (data) => {
    const { userId } = data;
    const user = users.get(userId);

    if (!user) {
      socket.emit('error', { message: 'User not found' });
      return;
    }

    // Check if there's someone waiting
    if (waitingQueue.length > 0) {
      const matchedUserId = waitingQueue.shift();
      const matchedUser = users.get(matchedUserId);

      if (matchedUser) {
        // Create private room
        const roomId = `private_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
        rooms.set(roomId, {
          name: 'Private Match',
          users: new Set([userId, matchedUserId]),
          createdAt: new Date(),
          isPublic: false
        });

        // Update user room associations
        user.roomId = roomId;
        matchedUser.roomId = roomId;

        // Join both users to room
        socket.join(roomId);
        io.sockets.sockets.get(matchedUser.socketId)?.join(roomId);

        // Notify both users
        socket.emit('matched', { roomId, userId: matchedUserId, alias: matchedUser.alias });
        io.to(matchedUser.socketId).emit('matched', { roomId, userId, alias: user.alias });

        console.log(`🤝 Match created: ${user.alias} <-> ${matchedUser.alias} in ${roomId}`);
      } else {
        // Matched user disconnected, add current user to queue
        waitingQueue.push(userId);
        console.log(`⏳ User added to waiting queue: ${user.alias}`);
      }
    } else {
      // Add to waiting queue
      waitingQueue.push(userId);
      console.log(`⏳ User added to waiting queue: ${user.alias}`);
    }
  });

  // Join specific room
  socket.on('join_room', (data) => {
    const { roomId, userId } = data;
    const user = users.get(userId);
    const room = rooms.get(roomId);

    if (!user) {
      socket.emit('error', { message: 'User not found' });
      return;
    }

    if (!room) {
      socket.emit('error', { message: 'Room not found' });
      return;
    }

    // Leave previous room if any
    if (user.roomId) {
      socket.leave(user.roomId);
      rooms.get(user.roomId)?.users.delete(userId);
    }

    // Join new room
    socket.join(roomId);
    room.users.add(userId);
    user.roomId = roomId;

    socket.emit('room_joined', { roomId, name: room.name });

    // Notify others in room
    socket.to(roomId).emit('user_joined', { userId, alias: user.alias });

    console.log(`🚪 ${user.alias} joined room: ${room.name}`);
  });

  // Send message
  socket.on('send_message', (data) => {
    const { roomId, content } = data;
    const userId = Array.from(users.entries())
      .find(([, u]) => u.socketId === socket.id)?.[0];

    const user = users.get(userId);

    if (!user || !roomId || user.roomId !== roomId) {
      socket.emit('error', { message: 'Invalid message context' });
      return;
    }

    if (!content || content.length > 500) {
      socket.emit('error', { message: 'Invalid message length' });
      return;
    }

    const messageData = {
      id: `msg_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      senderId: userId,
      senderAlias: user.alias,
      content: content,
      timestamp: new Date().toISOString()
    };

    // Broadcast to room (including sender)
    io.to(roomId).emit('message', messageData);

    console.log(`💬 Message in ${roomId} from ${user.alias}: ${content.substring(0, 50)}...`);
  });

  // Request private chat
  socket.on('request_private', (data) => {
    const { targetUserId, fromAlias } = data;
    const targetUser = users.get(targetUserId);

    if (targetUser) {
      io.to(targetUser.socketId).emit('private_request', {
        fromUserId: Array.from(users.entries())
          .find(([, u]) => u.socketId === socket.id)?.[0],
        fromAlias: fromAlias
      });

      console.log(`📨 Private request from ${fromAlias} to ${targetUser.alias}`);
    }
  });

  // Leave room
  socket.on('leave', (data) => {
    const { roomId, userId } = data;
    const user = users.get(userId);
    const room = rooms.get(roomId);

    if (user && room) {
      socket.leave(roomId);
      room.users.delete(userId);
      user.roomId = null;

      socket.to(roomId).emit('user_left', { userId, alias: user.alias });
      console.log(`🚪 ${user.alias} left room: ${room.name}`);
    }
  });

  // Disconnect
  socket.on('disconnect', () => {
    // Find user by socket ID
    const userId = Array.from(users.entries())
      .find(([, u]) => u.socketId === socket.id)?.[0];

    if (userId) {
      const user = users.get(userId);

      // Remove from waiting queue if present
      const queueIndex = waitingQueue.indexOf(userId);
      if (queueIndex > -1) {
        waitingQueue.splice(queueIndex, 1);
      }

      // Leave room and notify others
      if (user.roomId) {
        const room = rooms.get(user.roomId);
        if (room) {
          room.users.delete(userId);
          socket.to(user.roomId).emit('disconnect_notice', {
            userId,
            alias: user.alias
          });
        }
      }

      users.delete(userId);
      console.log(`❌ User disconnected: ${user.alias} (${userId})`);
      broadcastOnlineCount();
    } else {
      console.log(`❌ Client disconnected: ${socket.id}`);
    }
  });
});

// Start server
const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`\n🚀 HUSH Backend Server running on port ${PORT}`);
  console.log(`📡 Socket.IO ready for connections`);
  console.log(`🌐 Health check: http://localhost:${PORT}/health\n`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
  });
});
