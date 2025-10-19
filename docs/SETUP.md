# Setup Guide

## Prerequisites

### Required

- Node.js 18+ ([Download](https://nodejs.org/))
- Git ([Download](https://git-scm.com/))
- PostgreSQL 15+ OR Railway account
- MongoDB 7+ OR MongoDB Atlas account

### Recommended

- VS Code with extensions:
  - Prisma
  - ESLint
  - MongoDB for VS Code
- Postman or Thunder Client (API testing)

---

## Step 1: Database Setup

### Option A: Railway (PostgreSQL)

1. Go to [railway.app](https://railway.app)
2. Sign up with GitHub
3. Create new project → Provision PostgreSQL
4. Click PostgreSQL → Connect → Copy "Postgres Connection URL"
5. Save for later (goes in `.env.local`)

### Option B: Local PostgreSQL

```bash
# macOS
brew install postgresql@15
brew services start postgresql@15

# Ubuntu
sudo apt install postgresql-15
sudo systemctl start postgresql

# Create database
createdb mammo_chat
```

### MongoDB Setup (Atlas)

1. Go to [mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas)
2. Sign up → Create free M0 cluster
3. Database Access → Add user → Save credentials
4. Network Access → Add IP → Allow access from anywhere (dev only!)
5. Click "Connect" → "Connect your application"
6. Copy connection string → Replace `<password>` with your password
7. Save for later (goes in `.env.local`)

---

## Step 2: Project Setup

```bash
# Clone (if not already done)
git clone <repo-url>
cd mammo-chat

# Install dependencies
npm install

# Copy environment template
cp .env.example .env.local
```

---

## Step 3: Environment Configuration

Edit `.env.local`:

```bash
# Database URLs (from Step 1)
DATABASE_URL="postgresql://user:pass@host:5432/mammo_chat"
MONGODB_URI="mongodb+srv://user:pass@cluster.mongodb.net/mammo_chat"

# Generate this key (run: openssl rand -hex 32)
PSEUDONYM_SECRET_KEY="your-32-byte-hex-key-here"

# AI Provider (get from project lead)
AI_API_URL="https://core.heysol.ai"
AI_API_KEY="your-api-key"

NODE_ENV="development"
```

**Important:** Generate a strong pseudonymization key:

```bash
openssl rand -hex 32
```

Copy the output to `PSEUDONYM_SECRET_KEY` in `.env.local`

---

## Step 4: Database Initialization

```bash
# Generate Prisma client
npx prisma generate

# Run migrations (creates all tables)
npx prisma migrate dev --name init

# Verify with Prisma Studio
npx prisma studio
```

Prisma Studio should open at `http://localhost:5555` showing your tables.

---

## Step 5: Generate API Key

```bash
npm run generate-key "Development Testing"
```

**IMPORTANT:** Save the API key shown! It's only displayed once.

Example output:

```
✅ API Key Generated Successfully!

ID:         key_abc123
Name:       Development Testing
Scopes:     chat:read, chat:write
Rate Limit: 1000 requests/hour

🔑 API Key (SAVE THIS):
   sk_live_a1b2c3d4e5f6...

⚠️  Keep this secure!
```

---

## Step 6: Start Development Server

```bash
npm run dev
```

Server starts at `http://localhost:3000`

---

## Step 7: Test Authentication

```bash
# Test endpoint (should return 401)
curl http://localhost:3000/api/v1/test

# With your API key (should return 200)
curl -H "Authorization: Bearer YOUR_API_KEY" \
  http://localhost:3000/api/v1/test
```

Expected success response:

```json
{
  "message": "Authentication successful!",
  "apiKey": {
    "name": "Development Testing",
    "scopes": ["chat:read", "chat:write"],
    "rateLimit": 1000
  },
  "timestamp": "2025-10-18T12:00:00.000Z"
}
```

---

## Troubleshooting

### Database Connection Failed

```bash
# Check PostgreSQL is running
psql -U postgres -c "SELECT 1"

# Check MongoDB connection
mongosh "YOUR_MONGODB_URI"
```

### Prisma Errors

```bash
# Reset database (⚠️ deletes all data)
npx prisma migrate reset

# Regenerate client
npx prisma generate
```

### Port Already in Use

```bash
# Kill process on port 3000
lsof -ti:3000 | xargs kill -9

# Or use different port
PORT=3001 npm run dev
```

### API Key Not Working

- Ensure format: `sk_live_...` or `sk_test_...`
- Check it's not expired
- Verify it's marked as active in database (Prisma Studio)

---

## Next Steps

- Read [API Documentation](API.md)
- Review [Security Guidelines](SECURITY.md)
- Check [Contributing Guide](CONTRIBUTING.md)
- Start building!

---

## Getting Help

- Check `.claude/project-context.md` for project overview
- Review `prisma/schema.prisma` for data models
- Ask in project Slack/Discord
- Open GitHub issue
