# Mammo.Chat - Manual Setup Todo List

> **Status:** 🔴 Ready to Begin  
> **Estimated Time:** 2-3 hours for complete setup

---

## ✅ Phase 1: Account Creation (30 minutes)

### MongoDB Atlas Setup

- [ ] Go to https://www.mongodb.com/cloud/atlas/register
- [ ] Sign up with Google/GitHub (easiest)
- [ ] Verify email
- [ ] Complete account setup

### Railway Setup (PostgreSQL)

- [ ] Go to https://railway.app
- [ ] Sign up with GitHub
- [ ] Verify account
- [ ] Complete onboarding

### GitHub (if not already)

- [ ] Ensure GitHub account exists
- [ ] Set up SSH keys (optional but recommended)

---

## ✅ Phase 2: MongoDB Atlas Configuration (20 minutes)

### Create Cluster

- [ ] Click "Build a Database"
- [ ] Select **M0 FREE** tier
- [ ] Choose cloud provider: **AWS**
- [ ] Select region: **us-east-1** (or closest to you)
- [ ] Cluster name: `mammo-chat-dev`
- [ ] Click "Create"
- [ ] Wait ~3-5 minutes for cluster creation

### Configure Database Access

- [ ] Navigate to "Database Access" (left sidebar)
- [ ] Click "Add New Database User"
- [ ] Username: `mammo_admin`
- [ ] Password: Click "Autogenerate Secure Password" → **COPY AND SAVE IT!**
- [ ] Database User Privileges: Select "Read and write to any database"
- [ ] Click "Add User"

### Configure Network Access

- [ ] Navigate to "Network Access" (left sidebar)
- [ ] Click "Add IP Address"
- [ ] Click "Allow Access from Anywhere" (0.0.0.0/0)
  - ⚠️ For development only! Restrict in production
- [ ] Confirm

### Get Connection String

- [ ] Navigate to "Database" (left sidebar)
- [ ] Click "Connect" on your cluster
- [ ] Choose "Connect your application"
- [ ] Driver: **Node.js**, Version: **5.5 or later**
- [ ] Copy the connection string (looks like: `mongodb+srv://mammo_admin:<password>@cluster...`)
- [ ] **IMPORTANT:** Replace `<password>` with the password you saved earlier
- [ ] Replace `<dbname>` with `mammo_chat`
- [ ] **SAVE THIS** - you'll need it for `.env.local`

**Final MongoDB URI should look like:**

```
mongodb+srv://mammo_admin:YOUR_PASSWORD@mammo-chat-dev.xxxxx.mongodb.net/mammo_chat?retryWrites=true&w=majority
```

---

## ✅ Phase 3: Railway PostgreSQL Setup (15 minutes)

### Create Project

- [ ] Log into Railway dashboard
- [ ] Click "New Project"
- [ ] Select "Provision PostgreSQL"
- [ ] Wait for database creation (~30 seconds)

### Get Connection Details

- [ ] Click on the PostgreSQL service card
- [ ] Go to "Connect" tab
- [ ] Find "Postgres Connection URL"
- [ ] Click "Copy" next to it
- [ ] **SAVE THIS** - you'll need it for `.env.local`

**Connection string looks like:**

```
postgresql://postgres:PASSWORD@containers-us-west-xxx.railway.app:5432/railway
```

### Optional: Rename Project

- [ ] Click project settings (top right)
- [ ] Rename to "Mammo Chat Dev"

---

## ✅ Phase 4: Project Environment Setup (20 minutes)

### Clone/Navigate to Project

```bash
cd mammo-chat  # or wherever your project is
```

### Create Environment File

- [ ] Run: `cp .env.example .env.local`
- [ ] Open `.env.local` in your editor

### Generate Secrets

- [ ] Open terminal and run:

```bash
openssl rand -hex 32
```

- [ ] Copy the output (64 character hex string)
- [ ] **SAVE THIS** as your `PSEUDONYM_SECRET_KEY`

### Fill in .env.local

- [ ] Paste **Railway PostgreSQL URL** into `DATABASE_URL`
- [ ] Paste **MongoDB Atlas URI** into `MONGODB_URI`
- [ ] Paste **generated hex string** into `PSEUDONYM_SECRET_KEY`
- [ ] Leave `AI_API_KEY` and `AI_API_URL` as placeholders for now

**Your `.env.local` should look like:**

```bash
DATABASE_URL="postgresql://postgres:PASSWORD@containers-us-west-xxx.railway.app:5432/railway"
MONGODB_URI="mongodb+srv://mammo_admin:PASSWORD@mammo-chat-dev.xxxxx.mongodb.net/mammo_chat?retryWrites=true&w=majority"
PSEUDONYM_SECRET_KEY="a1b2c3d4e5f6...64-char-hex-string"
AI_API_URL="https://core.heysol.ai"
AI_API_KEY="placeholder-for-now"
NODE_ENV="development"
LOG_LEVEL="debug"
ENABLE_CRON="false"
```

### Verify .env.local is in .gitignore

- [ ] Run: `cat .gitignore | grep .env`
- [ ] Should see: `.env*` or `.env.local`
- [ ] If not, add it: `echo ".env.local" >> .gitignore`

---

## ✅ Phase 5: Database Initialization (15 minutes)

### Install Dependencies (if not done)

```bash
npm install
```

- [ ] Wait for installation to complete
- [ ] No errors should appear

### Generate Prisma Client

```bash
npx prisma generate
```

- [ ] Should see: "✔ Generated Prisma Client"
- [ ] No errors

### Run Database Migrations

```bash
npx prisma migrate dev --name init
```

- [ ] Should see: "Your database is now in sync with your schema"
- [ ] Should see: "✔ Generated Prisma Client"
- [ ] Check for any errors

### Verify Database Connection

```bash
npx prisma studio
```

- [ ] Browser opens to `http://localhost:5555`
- [ ] See all tables: `ApiKey`, `ApiKeyUsage`, `Organization`, `PatientMapping`, etc.
- [ ] Can click on tables and see empty data
- [ ] Close Prisma Studio (Ctrl+C in terminal)

### Test MongoDB Connection

```bash
npm run dev
```

- [ ] Server starts without errors
- [ ] No MongoDB connection errors in console
- [ ] See: "Ready on http://localhost:3000"
- [ ] Stop server (Ctrl+C)

---

## ✅ Phase 6: Generate First API Key (10 minutes)

### Generate Development Key

```bash
npm run generate-key "Development Testing"
```

**Expected Output:**

```
✅ API Key Generated Successfully!

ID:         cloxxxx...
Name:       Development Testing
Scopes:     chat:read, chat:write
Rate Limit: 1000 requests/hour

🔑 API Key (SAVE THIS):
   sk_live_a1b2c3d4e5f6...

⚠️  Keep this secure!
```

### Save Your API Key

- [ ] **COPY THE ENTIRE API KEY** (starts with `sk_live_`)
- [ ] Save it somewhere secure (password manager, secure note)
- [ ] ⚠️ You'll need this for all API testing!

### Create Test Key File (Optional but Recommended)

```bash
echo "DEVELOPMENT_API_KEY=sk_live_YOUR_KEY_HERE" > .env.test.local
echo ".env.test.local" >> .gitignore
```

- [ ] Replace `YOUR_KEY_HERE` with your actual key
- [ ] This keeps your test key handy but out of git

---

## ✅ Phase 7: Test Everything (15 minutes)

### Test 1: Server Starts

```bash
npm run dev
```

- [ ] Server starts on port 3000
- [ ] No errors in console
- [ ] See: "✓ Ready in XXms"

### Test 2: Health Check Without Auth (Should Fail)

In a new terminal:

```bash
curl http://localhost:3000/api/v1/test
```

- [ ] Should get: `{"error":"Missing or invalid Authorization header"}`
- [ ] Status code: 401
- [ ] ✅ This is correct! Auth is required.

### Test 3: Health Check With Auth (Should Succeed)

```bash
curl -H "Authorization: Bearer YOUR_API_KEY_HERE" \
  http://localhost:3000/api/v1/test
```

- [ ] Replace `YOUR_API_KEY_HERE` with your actual key
- [ ] Should get JSON response with:
  ```json
  {
    "message": "Authentication successful!",
    "apiKey": {
      "name": "Development Testing",
      "scopes": ["chat:read", "chat:write"],
      "rateLimit": 1000
    }
  }
  ```
- [ ] ✅ Success!

### Test 4: Verify Database Records

```bash
npx prisma studio
```

- [ ] Open `ApiKey` table
- [ ] See 1 record with your "Development Testing" key
- [ ] Open `ApiKeyUsage` table
- [ ] See records of your test API calls
- [ ] Close Prisma Studio

### Test 5: MongoDB Connection

```bash
# Still have dev server running
# Check terminal logs
```

- [ ] No MongoDB connection errors
- [ ] No authentication failures
- [ ] ✅ MongoDB connected successfully

---

## ✅ Phase 8: Generate Additional API Keys (10 minutes)

### Create Keys with Different Scopes

#### Key for Identity Mapping

```bash
npm run generate-key "Identity Mapping Service"
```

- [ ] Note the returned key (starts with `sk_live_`)
- [ ] Save it labeled as "Mapping Key"

Later you'll update this with specific scopes, but for now it has default `chat:read, chat:write`

#### Key for Testing

```bash
npm run generate-key "Testing Key"
```

- [ ] Save this as "Test Key"

### Organize Your Keys

Create a secure document with:

```
MAMMO CHAT API KEYS - DEVELOPMENT

Development Testing:
- Key: sk_live_abc...
- Scopes: chat:read, chat:write
- Purpose: General development

Identity Mapping Service:
- Key: sk_live_def...
- Scopes: chat:read, chat:write (will add identity:map later)
- Purpose: Creating patient pseudonyms

Testing Key:
- Key: sk_live_ghi...
- Scopes: chat:read, chat:write
- Purpose: Automated tests
```

---

## ✅ Phase 9: Documentation & Git (15 minutes)

### Verify Documentation

- [ ] Run: `ls docs/`
- [ ] Should see: `SETUP.md`, `API.md`, `SECURITY.md`, etc.
- [ ] If missing, run: `./generate-docs.sh`

### Initialize Git (if not done)

```bash
git init
git add .
git commit -m "Initial setup: Next.js + Prisma + MongoDB configured"
```

- [ ] Git repository initialized
- [ ] All files committed

### Create .gitignore Verification

```bash
cat .gitignore | grep -E "\.env|node_modules|\.next"
```

- [ ] Should see `.env*`
- [ ] Should see `node_modules`
- [ ] Should see `.next`

---

## ✅ Phase 10: Claude Code Setup (10 minutes)

### Verify .claude Directory

```bash
ls -la .claude/
```

- [ ] Should see: `project-context.md`, `architecture.md`, `priorities.md`

### Test Claude Code

```bash
claude
```

- [ ] Claude Code starts
- [ ] Try: "What is this project about?"
- [ ] Should describe Mammo.Chat accurately
- [ ] ✅ Context is working!

### Update Progress

- [ ] Open `.claude/progress.md`
- [ ] Add today's date and completed tasks
- [ ] Example:

```markdown
## 2025-10-18 (Day 1)

### Completed

- ✅ MongoDB Atlas cluster created
- ✅ Railway PostgreSQL provisioned
- ✅ Environment variables configured
- ✅ Prisma migrations run
- ✅ First API key generated
- ✅ All tests passing

### Working

- ✅ API authentication functional
- ✅ Database connections stable
- ✅ Can generate API keys

### Next

- [ ] Implement pseudonymization service
- [ ] Create identity mapping endpoints
- [ ] Build chat API
```

---

## 🎯 Final Verification Checklist

### Accounts & Services

- [ ] MongoDB Atlas account created
- [ ] Railway account created
- [ ] MongoDB cluster running (M0 free tier)
- [ ] Railway PostgreSQL running
- [ ] Both databases accessible

### Environment

- [ ] `.env.local` exists with all values
- [ ] `DATABASE_URL` set (Railway PostgreSQL)
- [ ] `MONGODB_URI` set (Atlas)
- [ ] `PSEUDONYM_SECRET_KEY` generated (32+ chars)
- [ ] `.env.local` in `.gitignore`

### Database

- [ ] Prisma client generated
- [ ] Migrations run successfully
- [ ] Can open Prisma Studio
- [ ] All tables visible in Studio
- [ ] MongoDB connection successful

### API Keys

- [ ] At least 1 API key generated
- [ ] API keys saved securely
- [ ] Can authenticate with key
- [ ] API key usage logged in database

### Testing

- [ ] Server starts without errors
- [ ] Health check endpoint works
- [ ] Authentication blocks unauthenticated requests
- [ ] Authentication allows authenticated requests
- [ ] Database records test API calls

### Documentation

- [ ] All docs/ files generated
- [ ] .claude/ directory set up
- [ ] README.md in place
- [ ] Git repository initialized

---

## 🚀 You're Ready!

### What You've Accomplished

✅ Complete development environment  
✅ Working database connections  
✅ API key authentication system  
✅ First successful API call  
✅ Full documentation in place  
✅ Claude Code configured

### Next Steps

1. **Start Day 1 Development** - Use `.claude/prompts/setup.md` with Claude Code
2. **Implement Pseudonymization** - Follow Document 03
3. **Build Identity APIs** - Follow Document 03
4. **Create Chat Endpoint** - Follow Document 05

### Quick Commands Reference

```bash
# Start development
npm run dev

# Generate API key
npm run generate-key "Name"

# View database
npx prisma studio

# Run tests
npm test

# Check types
npm run type-check

# Use Claude Code
claude
```

---

## 🆘 Troubleshooting

### MongoDB Connection Failed

```bash
# Check connection string format
echo $MONGODB_URI  # Should have password and database name

# Test connection
mongosh "YOUR_MONGODB_URI"
```

### PostgreSQL Connection Failed

```bash
# Verify Railway is running
# Go to railway.app dashboard
# Check PostgreSQL service is active

# Test connection
psql "YOUR_DATABASE_URL"
```

### Can't Generate API Keys

```bash
# Ensure migrations ran
npx prisma migrate status

# If needed, reset and re-migrate
npx prisma migrate reset
npx prisma migrate dev --name init
```

### Server Won't Start

```bash
# Check for port conflicts
lsof -ti:3000 | xargs kill -9

# Clear Next.js cache
rm -rf .next

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install
```

---

## 📝 Keep This Checklist

- [ ] Print or save this checklist
- [ ] Check off items as you complete them
- [ ] Refer back when setting up new environments
- [ ] Share with team members

---

**Estimated Total Time:** 2-3 hours  
**Difficulty:** Beginner-Intermediate  
**Status:** Ready to begin! 🎉

**Questions?** Check docs/SETUP.md or use Claude Code for help!
