# HUSH Backend

Anonymous real-time chat backend powered by Socket.IO.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create `.env` file (copy from `.env.example`):
```bash
cp .env.example .env
```

3. Start the server:
```bash
# Development (with auto-reload)
npm run dev

# Production
npm start
```

## API Endpoints

- `GET /health` - Health check endpoint

## Socket Events

### Client → Server
- `join` - User joins the app
- `find_random` - Find random match
- `join_room` - Join specific room
- `send_message` - Send message to room
- `request_private` - Request private chat
- `leave` - Leave current room

### Server → Client
- `online_count` - Broadcast online user count
- `matched` - User matched with another
- `room_joined` - Successfully joined room
- `message` - New message in room
- `private_request` - Private chat request
- `user_joined` - User joined room
- `user_left` - User left room
- `disconnect_notice` - User disconnected
- `error` - Error message

## Environment Variables

- `PORT` - Server port (default: 3000)
- `NODE_ENV` - Environment (development/production)
- `CORS_ORIGIN` - CORS origin (default: *)
- `MAX_MESSAGE_LENGTH` - Max message length (default: 500)
- `MAX_USERNAME_LENGTH` - Max username length (default: 30)

## Deployment

This server can be deployed to:
- Render
- Railway
- Heroku
- AWS EC2
- Google Cloud Run
- Any Node.js hosting platform

Make sure to set environment variables on your hosting platform.
