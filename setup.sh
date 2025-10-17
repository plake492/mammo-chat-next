#!/bin/bash

# generate-docs.sh
# Generates all documentation files for Mammo.Chat project

set -e  # Exit on error

echo "🚀 Generating Mammo.Chat documentation files..."
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to create file with content
create_file() {
    local filepath=$1
    local content=$2
    
    # Create directory if it doesn't exist
    mkdir -p "$(dirname "$filepath")"
    
    # Write content to file
    echo "$content" > "$filepath"
    
    echo -e "${GREEN}✓${NC} Created: ${BLUE}$filepath${NC}"
}

# ============================================
# Main README.md
# ============================================
create_file "README.md" '# Mammo.Chat™

> HIPAA-compliant AI-powered breast cancer navigation API

## 🎯 Overview

Mammo.Chat is an API-first platform that provides breast cancer patients with AI-guided navigation through screening, diagnosis, and treatment options, sourced from trusted medical resources.

**Key Features:**
- 🔐 API key authentication with scope-based permissions
- 🔒 Cryptographic pseudonymization for patient privacy (HIPAA compliant)
- 🤖 AI-powered chat with context awareness
- 🔬 Automated clinical trials matching
- 📊 Comprehensive audit logging

## 🏗️ Architecture

- **Backend:** Next.js 14 (API Routes only, TypeScript)
- **Databases:** PostgreSQL (Prisma ORM), MongoDB
- **Auth:** Custom API key system (bcrypt, scopes, rate limiting)
- **Security:** HMAC-SHA256 pseudonymization + AES-256-GCM encryption

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- PostgreSQL 15+ (or Railway account)
- MongoDB 7+ (or MongoDB Atlas account)

### Installation

```bash
# Clone repository
git clone <repo-url>
cd mammo-chat

# Install dependencies
npm install

# Set up environment
cp .env.example .env.local
# Edit .env.local with your database credentials

# Generate pseudonymization key
openssl rand -hex 32  # Copy to PSEUDONYM_SECRET_KEY in .env.local

# Set up database
npx prisma migrate dev --name init
npx prisma generate

# Start development server
npm run dev
```

### Generate Your First API Key

```bash
npm run generate-key "Development Testing"
# Save the key it outputs!
```

### Test Authentication

```bash
curl -H "Authorization: Bearer YOUR_KEY" \
  http://localhost:3000/api/v1/test
```

## 📚 Documentation

- [Setup Guide](docs/SETUP.md) - Detailed setup instructions
- [API Reference](docs/API.md) - Complete API documentation
- [Security Guide](docs/SECURITY.md) - Security best practices
- [Deployment Guide](docs/DEPLOYMENT.md) - Production deployment
- [Contributing](docs/CONTRIBUTING.md) - How to contribute

## 🧪 Testing

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Run with coverage
npm run test:coverage
```

## 🔑 Available Scripts

```bash
npm run dev              # Start development server
npm run build            # Production build
npm run start            # Start production server

npm run db:generate      # Generate Prisma client
npm run db:migrate       # Run database migrations
npm run db:studio        # Open Prisma Studio

npm run generate-key     # Generate API key
npm run type-check       # Check TypeScript errors
```

## 🏥 HIPAA Compliance

This system implements:
- ✅ Encryption at rest and in transit
- ✅ Pseudonymization of all patient data
- ✅ Comprehensive audit logging
- ✅ Access control with API scopes
- ✅ Rate limiting

See [SECURITY.md](docs/SECURITY.md) for details.

## 📊 Project Status

**Current Phase:** Development (Week 1)

- [x] Project setup
- [x] Database schema
- [ ] API key authentication (In Progress)
- [ ] Pseudonymization system
- [ ] Chat API
- [ ] Clinical trials ingestion

## 🤝 Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for guidelines.

## 📄 License

[License Type] - See LICENSE file

## 🙏 Acknowledgments

- Built with support from iCORP
- AI provided by core.heysol.ai
- Trusted sources: BreastCancer.org, Komen.org

---

**Need help?** Check the [docs](docs/) folder or contact the team.'

# ============================================
# docs/SETUP.md
# ============================================
create_file "docs/SETUP.md" '# Setup Guide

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

**IMPORTANT:** Save the API key shown! It'\''s only displayed once.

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
- Check it'\''s not expired
- Verify it'\''s marked as active in database (Prisma Studio)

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
- Open GitHub issue'

# ============================================
# docs/API.md
# ============================================
create_file "docs/API.md" '# API Reference

Base URL: `http://localhost:3000` (development)

## Authentication

All endpoints require API key authentication:

```
Authorization: Bearer sk_live_your_api_key_here
```

Get an API key:
```bash
npm run generate-key "Your Integration Name"
```

---

## Endpoints

### Health Check

**GET** `/api/v1/test`

Test authentication and API connectivity.

**Scopes Required:** Any valid API key

**Response:**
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

**Example:**
```bash
curl -H "Authorization: Bearer sk_live_..." \
  http://localhost:3000/api/v1/test
```

---

### Chat

**POST** `/api/v1/chat`

Send a chat message and get AI response.

**Scopes Required:** `chat:write`

**Request Body:**
```json
{
  "message": "What is a mammogram?",
  "patientPseudonym": "p_abc123...",
  "sessionId": "session_p_abc123_1234567890" // optional
}
```

**Response:**
```json
{
  "sessionId": "session_p_abc123_1234567890",
  "message": "A mammogram is an X-ray picture of the breast...",
  "isNewSession": false
}
```

**Example:**
```bash
curl -X POST http://localhost:3000/api/v1/chat \
  -H "Authorization: Bearer sk_live_..." \
  -H "Content-Type: application/json" \
  -d '\''{
    "message": "What is a mammogram?",
    "patientPseudonym": "p_abc123..."
  }'\''
```

**Errors:**
- `400` - Missing required fields
- `401` - Invalid or missing API key
- `403` - Insufficient permissions (missing `chat:write` scope)
- `429` - Rate limit exceeded

---

### Map Identity (Internal)

**POST** `/api/v1/internal/map-identity`

Create a pseudonym mapping for a patient.

**Scopes Required:** `identity:map`

**Request Body:**
```json
{
  "patientId": "MRN-12345",
  "organizationId": "org_hospital_xyz"
}
```

**Response:**
```json
{
  "pseudonym": "p_a1b2c3d4e5f6789012345678901234",
  "existing": false,
  "message": "Mapping created successfully"
}
```

**Example:**
```bash
curl -X POST http://localhost:3000/api/v1/internal/map-identity \
  -H "Authorization: Bearer sk_live_..." \
  -H "Content-Type: application/json" \
  -d '\''{
    "patientId": "MRN-12345",
    "organizationId": "org_test"
  }'\''
```

**Security Notes:**
- Patient ID is encrypted before storage
- Pseudonym is deterministic (same ID → same pseudonym)
- All operations are audit logged with `phiAccessed: true`

---

### Resolve Identity (Internal)

**POST** `/api/v1/internal/resolve-identity`

Resolve a pseudonym back to the real patient ID.

⚠️ **HIGHLY RESTRICTED** - Only use when absolutely necessary.

**Scopes Required:** `identity:resolve`

**Request Body:**
```json
{
  "pseudonym": "p_a1b2c3d4e5f6789012345678901234"
}
```

**Response:**
```json
{
  "pseudonym": "p_a1b2c3d4e5f6789012345678901234",
  "patientId": "MRN-12345"
}
```

**Example:**
```bash
curl -X POST http://localhost:3000/api/v1/internal/resolve-identity \
  -H "Authorization: Bearer sk_internal_..." \
  -H "Content-Type: application/json" \
  -d '\''{
    "pseudonym": "p_abc123..."
  }'\''
```

**Security Notes:**
- Only resolves pseudonyms from same organization
- Every resolution is audit logged with IP and API key
- Rate limited aggressively
- Requires special API key with `identity:resolve` scope

---

## API Scopes

### Public Scopes
- `chat:read` - Read chat history
- `chat:write` - Send chat messages
- `trials:read` - Search clinical trials

### Internal Scopes
- `identity:map` - Create pseudonym mappings
- `identity:resolve` - Resolve pseudonym to real patient ID

### Admin Scopes
- `admin:keys` - Manage API keys
- `admin:usage` - View usage statistics
- `admin:*` - All admin operations

---

## Rate Limiting

Rate limits are per API key, configurable when generating the key (default: 1000 requests/hour).

**Response when rate limited:**
```json
{
  "error": "Rate limit exceeded",
  "message": "Maximum 1000 requests per hour"
}
```

**Status Code:** `429 Too Many Requests`

**Headers:**
```
Retry-After: 3600
```

---

## Error Responses

All errors follow this format:

```json
{
  "error": "Error type",
  "message": "Detailed error message"
}
```

**Common Status Codes:**
- `400` - Bad Request (invalid input)
- `401` - Unauthorized (missing/invalid API key)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found
- `429` - Too Many Requests (rate limited)
- `500` - Internal Server Error

---

## Usage Examples

### Complete Chat Flow

```bash
# 1. Create patient pseudonym
PSEUDONYM=$(curl -X POST http://localhost:3000/api/v1/internal/map-identity \
  -H "Authorization: Bearer $MAP_KEY" \
  -H "Content-Type: application/json" \
  -d '\''{"patientId": "MRN-12345", "organizationId": "org_test"}'\'' \
  | jq -r '\''.pseudonym'\'')

# 2. Send chat message
SESSION=$(curl -X POST http://localhost:3000/api/v1/chat \
  -H "Authorization: Bearer $CHAT_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"What is a mammogram?\", \"patientPseudonym\": \"$PSEUDONYM\"}" \
  | jq -r '\''.sessionId'\'')

# 3. Continue conversation
curl -X POST http://localhost:3000/api/v1/chat \
  -H "Authorization: Bearer $CHAT_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"message\": \"When should I get screened?\",
    \"patientPseudonym\": \"$PSEUDONYM\",
    \"sessionId\": \"$SESSION\"
  }"
```

---

## Testing

Use the included test script:

```bash
# Generate test data and run API tests
npm run test:api
```

Or use Postman:
1. Import `postman/mammo-chat-collection.json`
2. Set environment variable `API_KEY`
3. Run collection

---

## Support

- Report API bugs: GitHub Issues
- Questions: Project Slack
- Documentation: `/docs` folder'

# ============================================
# docs/SECURITY.md
# ============================================
create_file "docs/SECURITY.md" '# Security Guidelines

## Overview

Mammo.Chat handles Protected Health Information (PHI) and must comply with HIPAA regulations. This document outlines security practices and requirements.

---

## HIPAA Compliance

### Technical Safeguards

✅ **Encryption at Rest**
- PostgreSQL: Database-level encryption
- MongoDB: Cluster encryption enabled
- Patient IDs: AES-256-GCM encrypted before storage

✅ **Encryption in Transit**
- TLS 1.3 for all API connections
- HTTPS enforced in production
- No unencrypted data transmission

✅ **Access Control**
- API key authentication (bcrypt hashed)
- Scope-based authorization
- Rate limiting per API key
- Automatic session timeout (15 min inactivity)

✅ **Audit Logging**
- All PHI access logged
- Immutable audit trail
- IP address and API key tracking
- 7-year retention (HIPAA requirement)

---

## Pseudonymization

### How It Works

**Patient ID → Pseudonym:**
```
Real ID: "MRN-12345"
   ↓ HMAC-SHA256 with SECRET_KEY
Pseudonym: "p_a1b2c3d4e5f6789012345678901234"
```

**Storage:**
- Pseudonym stored in MongoDB (chat history)
- Real ID encrypted (AES-256-GCM) and stored in PostgreSQL
- Mapping requires `identity:resolve` scope to access

### Key Properties

✅ **Deterministic** - Same ID always produces same pseudonym
✅ **One-Way** - Cannot reverse without SECRET_KEY
✅ **Unlinkable** - Different IDs produce different pseudonyms
✅ **Auditable** - All identity resolutions logged

---

## API Key Security

### Generation

```bash
# Keys are 64 random hex characters
sk_live_a1b2c3d4e5f6...

# Stored as bcrypt hash (never plaintext)
$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy
```

### Best Practices

✅ **DO:**
- Generate separate keys for each integration
- Use different keys for dev/staging/prod
- Rotate keys quarterly
- Revoke unused keys immediately
- Store keys in secure vault (not code)

❌ **DON'\''T:**
- Commit keys to version control
- Share keys between environments
- Use keys in client-side code
- Log keys in application logs
- Send keys via unencrypted channels

### Scope Assignment

**Principle of Least Privilege:**
- Only grant necessary scopes
- Use specific scopes, not wildcards
- Regularly audit scope usage

**Example:**
```bash
# ❌ Bad: Too permissive
scopes: ["admin:*"]

# ✅ Good: Specific permissions
scopes: ["chat:read", "chat:write", "trials:read"]
```

---

## Data Storage Rules

### PostgreSQL (Metadata)

✅ **Can Store:**
- Encrypted patient IDs
- Pseudonyms
- API keys (hashed)
- Audit logs
- System configuration

❌ **Cannot Store:**
- Real patient IDs (must be encrypted)
- Plaintext API keys
- Unencrypted PHI

### MongoDB (Chat History)

✅ **Can Store:**
- Pseudonyms only
- Chat messages (de-identified)
- Session data (no PII)

❌ **Cannot Store:**
- Real patient IDs
- Names, addresses, phone numbers
- Medical record numbers
- Any identifiable information

---

## Incident Response

### If API Key Compromised

1. **Immediate Actions:**
   ```bash
   # Revoke the key
   npm run revoke-key <KEY_ID>
   
   # Review audit logs
   npm run audit-logs --key-id <KEY_ID>
   ```

2. **Investigation:**
   - Check API usage logs for suspicious activity
   - Identify what data was accessed
   - Determine compromise scope

3. **Notification:**
   - Alert security team
   - Notify affected organizations
   - Document incident

### If SECRET_KEY Compromised

⚠️ **CRITICAL INCIDENT**

1. **Immediate Actions:**
   - Rotate SECRET_KEY immediately
   - Regenerate all pseudonyms
   - Audit all identity resolutions
   
2. **Investigation:**
   - How was key exposed?
   - Was any PHI accessed?
   - Review all audit logs

3. **Reporting:**
   - File HIPAA breach report (if PHI accessed)
   - Notify affected parties
   - Implement additional controls

---

## Security Checklist

### Development

- [ ] `.env.local` in `.gitignore`
- [ ] No hardcoded credentials in code
- [ ] All secrets in environment variables
- [ ] Proper error handling (no data leakage)
- [ ] Input validation on all endpoints

### Testing

- [ ] Unit tests for crypto functions
- [ ] Integration tests for auth flow
- [ ] Security tests for common vulnerabilities
- [ ] Penetration testing before production

### Deployment

- [ ] HTTPS/TLS 1.3 enforced
- [ ] Secrets in secure vault (AWS Secrets Manager)
- [ ] Database backups encrypted
- [ ] Monitoring and alerting configured
- [ ] Incident response plan documented

### Operations

- [ ] Regular security audits (quarterly)
- [ ] Key rotation schedule (90 days)
- [ ] Audit log reviews (monthly)
- [ ] Vulnerability scanning (weekly)
- [ ] Dependency updates (monthly)

---

## Vulnerability Reporting

**DO NOT** create public GitHub issues for security vulnerabilities.

**Instead:**
1. Email: security@mammochat.com
2. Include: Description, steps to reproduce, impact
3. Allow 48 hours for initial response
4. Coordinated disclosure after patch

---

## Compliance Certifications

### Current Status
- [ ] HIPAA Risk Assessment (In Progress)
- [ ] Penetration Testing (Scheduled)
- [ ] SOC 2 Type II (Planned)

### Required BAAs
- [x] AWS (Infrastructure)
- [x] MongoDB Atlas (Database)
- [ ] Auth0 (If used)
- [ ] core.heysol.ai (AI Provider)

---

## Additional Resources

- [HIPAA Security Rule](https://www.hhs.gov/hipaa/for-professionals/security/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)

---

**Last Updated:** 2025-10-18
**Next Review:** 2026-01-18'

# ============================================
# src/app/api/v1/README.md
# ============================================
create_file "src/app/api/v1/README.md" '# API Routes

All API routes are in `/api/v1/` for versioning.

## Structure

```
/api/v1/
  ├── test/              # Health check endpoint
  ├── chat/              # Chat functionality
  ├── trials/            # Clinical trials search
  ├── internal/          # Internal endpoints (restricted)
  │   ├── map-identity/
  │   └── resolve-identity/
  └── admin/             # Admin endpoints
      ├── api-keys/
      └── usage/
```

## Implementation Pattern

All routes follow this pattern:

```typescript
import { NextRequest, NextResponse } from '\''next/server'\'';
import { apiAuthMiddleware } from '\''@/middleware/apiAuth'\'';
import { requireScopes } from '\''@/middleware/scopeCheck'\'';

export async function POST(request: NextRequest) {
  // 1. Authenticate
  const authResult = await apiAuthMiddleware(request);
  if (authResult) return authResult;
  
  // 2. Check scopes
  const scopeResult = await requireScopes(request, ['\''required:scope'\'']);
  if (scopeResult) return scopeResult;
  
  // 3. Parse and validate input
  const body = await request.json();
  
  // 4. Business logic
  // ...
  
  // 5. Return response
  return NextResponse.json({ data });
}
```

## Adding New Endpoints

1. Create folder: `src/app/api/v1/your-endpoint/`
2. Create file: `route.ts`
3. Implement handler (GET/POST/PUT/DELETE)
4. Add authentication and scope checks
5. Add to API documentation
6. Write tests

## Testing

Test any endpoint:

```bash
curl -X POST http://localhost:3000/api/v1/endpoint \
  -H "Authorization: Bearer sk_live_..." \
  -H "Content-Type: application/json" \
  -d '\''{"key": "value"}'\''
```'

# ============================================
# src/lib/README.md
# ============================================
create_file "src/lib/README.md" '# Core Libraries

Shared utilities and services used throughout the application.

## Files

### `prisma.ts`
PostgreSQL client singleton.

```typescript
import { prisma } from '\''@/lib/prisma'\'';

const users = await prisma.user.findMany();
```

### `mongodb.ts`
MongoDB client singleton.

```typescript
import clientPromise from '\''@/lib/mongodb'\'';

const client = await clientPromise;
const db = client.db('\''mammo_chat'\'');
```

### `pseudonymization.ts`
Cryptographic pseudonymization service.

```typescript
import { PseudonymizationService } from '\''@/lib/pseudonymization'\'';

// Generate pseudonym (deterministic)
const pseudonym = PseudonymizationService.generatePseudonym('\''MRN-12345'\'');
// Returns: p_abc123...

// Encrypt patient ID
const encrypted = PseudonymizationService.encrypt('\''MRN-12345'\'');

// Decrypt
const decrypted = PseudonymizationService.decrypt(encrypted);

// Validate format
const isValid = PseudonymizationService.isValidPseudonym('\''p_abc123...'\'');
```

### `chat-history.ts`
MongoDB chat history management.

```typescript
import { chatHistoryService } from '\''@/lib/chat-history'\'';

// Create session
const sessionId = await chatHistoryService.createSession('\''p_abc123...'\'');

// Add message
await chatHistoryService.addMessage(sessionId, {
  role: '\''user'\'',
  content: '\''Hello'\'',
  timestamp: new Date()
});

// Get messages
const messages = await chatHistoryService.getMessages(sessionId);

// Get context window (last 10)
const context = await chatHistoryService.getContextWindow(sessionId);
```

### `ai-client.ts`
AI API client (core.heysol.ai).

```typescript
import { sendChatMessage } from '\''@/lib/ai-client'\'';

const response = await sendChatMessage({
  sessionId: '\''session_123'\'',
  messages: contextWindow
});
```

## Testing

```bash
# Test individual library
npm test src/lib/pseudonymization.test.ts

# Test all libraries
npm test src/lib
```'

# ============================================
# src/middleware/README.md
# ============================================
create_file "src/middleware/README.md" '# Middleware

Request processing middleware for authentication, authorization, and validation.

## Files

### `apiAuth.ts`
API key authentication middleware.

**Usage:**
```typescript
import { apiAuthMiddleware } from '\''@/middleware/apiAuth'\'';

export async function POST(request: NextRequest) {
  const authResult = await apiAuthMiddleware(request);
  if (authResult) return authResult; // Auth failed
  
  // Auth successful, continue...
}
```

**Features:**
- Validates Bearer token format
- Checks bcrypt hash against database
- Enforces rate limiting
- Logs all requests
- Attaches API key info to request

### `scopeCheck.ts`
Scope-based authorization.

**Usage:**
```typescript
import { requireScopes } from '\''@/middleware/scopeCheck'\'';

export async function POST(request: NextRequest) {
  await apiAuthMiddleware(request);
  
  const scopeResult = await requireScopes(request, ['\''chat:write'\'']);
  if (scopeResult) return scopeResult; // Insufficient permissions
  
  // Has required scopes, continue...
}
```

**Features:**
- Checks exact scope matches
- Supports wildcard scopes (admin:*)
- Returns 403 with required scopes listed

## Adding New Middleware

1. Create file in `src/middleware/`
2. Export async function that returns `NextResponse | null`
3. Return `null` on success
4. Return `NextResponse` with error on failure
5. Add tests in `__tests__/middleware/`'

# ============================================
# scripts/README.md
# ============================================
create_file "scripts/README.md" '# Scripts

Utility scripts for development and operations.

## Available Scripts

### `generate-api-key.ts`
Generate new API keys.

```bash
# Basic usage
npm run generate-key "Key Name"

# With organization
npm run generate-key "Hospital XYZ" org_hospital_xyz

# The script will output the API key - SAVE IT!
```

**Output:**
```
✅ API Key Generated Successfully!

ID:         key_abc123
Name:       Hospital XYZ
Scopes:     chat:read, chat:write
Rate Limit: 1000 requests/hour

🔑 API Key (SAVE THIS):
   sk_live_a1b2c3d4e5f6...

⚠️  Keep this secure

bash# Continue the generate-docs.sh script from where it left off

!
list-api-keys.ts (TODO)
List all API keys.
bashnpm run list-keys
revoke-api-key.ts (TODO)
Revoke an API key.
bashnpm run revoke-key <key-id>
````

## Creating New Scripts

1. Create TypeScript file in `scripts/`
2. Add to `package.json` scripts section
3. Use existing patterns (Prisma client, error handling)
4. Document usage here'

# ============================================
# __tests__/README.md
# ============================================
create_file "__tests__/README.md" '# Testing

## Structure
````
__tests__/
  ├── unit/              # Unit tests for isolated functions
  ├── integration/       # Integration tests for full flows
  └── security/          # Security and penetration tests
Running Tests
bash# All tests
npm test

# Watch mode
npm run test:watch

# With coverage
npm run test:coverage

# Specific file
npm test pseudonymization.test.ts
Writing Tests
Unit Test Example
typescript// __tests__/unit/pseudonymization.test.ts
import { PseudonymizationService } from '\''@/lib/pseudonymization'\'';

describe('\''PseudonymizationService'\'', () => {
  it('\''generates consistent pseudonyms'\'', () => {
    const p1 = PseudonymizationService.generatePseudonym('\''MRN-12345'\'');
    const p2 = PseudonymizationService.generatePseudonym('\''MRN-12345'\'');
    expect(p1).toBe(p2);
  });
});
Integration Test Example
typescript// __tests__/integration/chat-flow.test.ts
import { POST as chatPost } from '\''@/app/api/v1/chat/route'\'';

describe('\''Chat Flow'\'', () => {
  it('\''completes full chat flow'\'', async () => {
    // Create mapping
    // Send chat message
    // Verify response
    // Check database records
  });
});
Coverage Goals

Overall: 80%+
Critical paths: 100% (auth, pseudonymization)
API routes: 90%+

CI/CD
Tests run automatically on:

Every commit (GitHub Actions)
Before deployment
Scheduled daily runs'

============================================
prisma/README.md
============================================
create_file "prisma/README.md" '# Database Schema
Overview
The database uses PostgreSQL with Prisma ORM for type-safe database access.
Models
Core Models

ApiKey - API key authentication
ApiKeyUsage - Request logging and analytics
Organization - Multi-tenant support
PatientMapping - Pseudonym to encrypted patient ID mapping
ClinicalTrial - Clinical trial metadata
AuditLog - HIPAA-compliant audit trail
SystemConfig - Application configuration

Common Operations
Generate Client
bashnpx prisma generate
Create Migration
bashnpx prisma migrate dev --name description
Reset Database
bash# ⚠️ This deletes all data!
npx prisma migrate reset
Open Studio
bashnpx prisma studio
Seed Data
bashnpm run db:seed
````

## Schema Changes

1. Edit `schema.prisma`
2. Run `npx prisma migrate dev --name change_description`
3. Commit both `schema.prisma` and migration files
4. Update TypeScript types: `npx prisma generate`

## Indexes

Key indexes for performance:
- `ApiKey`: `isActive`, `expiresAt`
- `PatientMapping`: `pseudonym`, `organizationId`
- `ClinicalTrial`: `nctId`, `status`, `conditions`
- `AuditLog`: `phiAccessed`, `timestamp`

## Relationships
````
Organization
  ├── ApiKey (1:many)
  └── PatientMapping (1:many)

ApiKey
  └── ApiKeyUsage (1:many)
````'

# ============================================
# docs/CONTRIBUTING.md
# ============================================
create_file "docs/CONTRIBUTING.md" '# Contributing Guide

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone <your-fork-url>`
3. Create a branch: `git checkout -b feature/your-feature`
4. Follow the [Setup Guide](SETUP.md)

## Development Workflow

### 1. Before Starting

- Check existing issues/PRs
- Discuss major changes in issues first
- Review `.claude/project-context.md` for project understanding

### 2. Making Changes
```bash
# Create feature branch
git checkout -b feature/your-feature

# Make changes
# ...

# Run tests
npm test

# Type check
npm run type-check

# Format code
npm run format
```

### 3. Commit Guidelines

Follow conventional commits:
````
feat: add trial search endpoint
fix: resolve authentication timeout
docs: update API documentation
test: add pseudonymization tests
refactor: improve error handling
chore: update dependencies
4. Pull Request

Fill out PR template completely
Link related issues
Ensure all tests pass
Request review from maintainers

Code Standards
TypeScript

Use strict mode
No any types without justification
Export interfaces for public APIs
Document complex logic with comments

Error Handling
typescript// ✅ Good
try {
  const result = await riskyOperation();
  return NextResponse.json({ result });
} catch (error) {
  console.error('\''Operation failed:'\'', error);
  return NextResponse.json(
    { error: '\''Operation failed'\'' },
    { status: 500 }
  );
}

// ❌ Bad
const result = await riskyOperation(); // Uncaught error
return NextResponse.json({ result });
Security

Never commit secrets
Always validate input
Log PHI access with phiAccessed: true
Use pseudonyms in shared storage

Testing
Required Tests
Every PR must include:

Unit tests for new functions
Integration tests for new endpoints
Security tests for sensitive operations

Test Coverage
bash# Check coverage
npm run test:coverage

# Must maintain 80%+ coverage
Documentation
Update these when making changes:

API docs (docs/API.md) for new endpoints
README for setup changes
.claude/project-context.md for architectural decisions
Code comments for complex logic

Review Process

Automated checks (tests, linting)
Code review by 1+ maintainer
Security review for auth/crypto changes
Documentation review
Approval and merge

Security

Report vulnerabilities privately (see SECURITY.md)
Never commit API keys or secrets
Follow HIPAA guidelines for PHI
Test security implications

Questions?

Check existing documentation
Ask in GitHub issues
Join project Slack/Discord
Review .claude/ folder for context


Thank you for contributing! 🙏'
============================================
docs/DEPLOYMENT.md
============================================
create_file "docs/DEPLOYMENT.md" '# Deployment Guide
Pre-Deployment Checklist

 All tests passing
 Security audit completed
 Environment variables documented
 Database migrations ready
 Backup strategy in place
 Monitoring configured
 Rollback plan documented


Staging Deployment (Railway)
1. Set Up Railway Project
bash# Install Railway CLI
npm install -g @railway/cli

# Login
railway login

# Link project
railway init

# Add PostgreSQL
railway add postgresql
2. Configure Environment
bash# Set environment variables
railway variables set PSEUDONYM_SECRET_KEY=your-key
railway variables set AI_API_KEY=your-key
railway variables set NODE_ENV=production
railway variables set MONGODB_URI=your-mongodb-atlas-url

# View all variables
railway variables
3. Deploy
bash# Deploy current branch
railway up

# View logs
railway logs

# View deployment URL
railway open
4. Run Migrations
bash# Connect to railway environment
railway run npx prisma migrate deploy

# Generate Prisma client
railway run npx prisma generate
5. Generate Production API Keys
bashrailway run npm run generate-key "Production - Hospital XYZ"
````

---

## Production Deployment (AWS)

### Architecture
````
Route 53 (DNS)
    ↓
CloudFront (CDN)
    ↓
Application Load Balancer
    ↓
ECS Fargate (Containers)
    ├── API Service (3+ instances)
    └── Cron Service (1 instance)
    ↓
├── RDS PostgreSQL
├── MongoDB Atlas
└── Secrets Manager
1. Infrastructure Setup
RDS PostgreSQL
bash# Create RDS instance
aws rds create-db-instance \
  --db-instance-identifier mammo-chat-prod \
  --db-instance-class db.t3.medium \
  --engine postgres \
  --engine-version 15.3 \
  --allocated-storage 100 \
  --storage-encrypted \
  --master-username admin \
  --master-user-password <secure-password> \
  --backup-retention-period 30 \
  --vpc-security-group-ids sg-xxxxx
Secrets Manager
bash# Store secrets
aws secretsmanager create-secret \
  --name mammo-chat/production \
  --secret-string '{
    "DATABASE_URL": "postgresql://...",
    "MONGODB_URI": "mongodb+srv://...",
    "PSEUDONYM_SECRET_KEY": "...",
    "AI_API_KEY": "..."
  }'
ECS Cluster
bash# Create cluster
aws ecs create-cluster --cluster-name mammo-chat-prod

# Register task definition (see task-definition.json)
aws ecs register-task-definition --cli-input-json file://task-definition.json

# Create service
aws ecs create-service \
  --cluster mammo-chat-prod \
  --service-name api \
  --task-definition mammo-chat-api \
  --desired-count 3 \
  --launch-type FARGATE \
  --load-balancers targetGroupArn=arn:aws:...,containerName=api,containerPort=3000
2. Database Migration
bash# Run migrations (from local with production DB access)
DATABASE_URL="postgresql://prod-db-url" npx prisma migrate deploy

# Or via ECS task
aws ecs run-task \
  --cluster mammo-chat-prod \
  --task-definition mammo-chat-migrate \
  --launch-type FARGATE
3. Deploy Application
bash# Build Docker image
docker build -t mammo-chat-api:latest .

# Tag for ECR
docker tag mammo-chat-api:latest \
  <account-id>.dkr.ecr.us-east-1.amazonaws.com/mammo-chat-api:latest

# Push to ECR
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/mammo-chat-api:latest

# Update service
aws ecs update-service \
  --cluster mammo-chat-prod \
  --service api \
  --force-new-deployment
4. Monitoring Setup
CloudWatch Alarms
bash# High error rate
aws cloudwatch put-metric-alarm \
  --alarm-name api-high-error-rate \
  --alarm-description "API error rate > 5%" \
  --metric-name 5XXError \
  --namespace AWS/ApplicationELB \
  --statistic Sum \
  --period 300 \
  --evaluation-periods 2 \
  --threshold 5 \
  --comparison-operator GreaterThanThreshold

# High response time
aws cloudwatch put-metric-alarm \
  --alarm-name api-high-latency \
  --metric-name TargetResponseTime \
  --namespace AWS/ApplicationELB \
  --statistic Average \
  --period 60 \
  --evaluation-periods 2 \
  --threshold 2000 \
  --comparison-operator GreaterThanThreshold

Health Checks
Endpoint
Create src/app/api/health/route.ts:
typescriptexport async function GET() {
  // Check database connections
  // Check external services
  // Return status
  return NextResponse.json({
    status: '\''ok'\'',
    timestamp: new Date().toISOString(),
    version: process.env.npm_package_version
  });
}
Configure
bash# In load balancer health check
Path: /api/health
Interval: 30 seconds
Timeout: 5 seconds
Healthy threshold: 2
Unhealthy threshold: 3

Rollback Procedure
If Deployment Fails
bash# 1. Check logs
railway logs --tail 100
# or
aws logs tail /ecs/mammo-chat-api --follow

# 2. Rollback to previous version
railway rollback
# or
aws ecs update-service \
  --cluster mammo-chat-prod \
  --service api \
  --task-definition mammo-chat-api:<previous-revision>

# 3. Verify health check
curl https://api.mammochat.com/api/health
If Database Migration Fails
bash# 1. Check migration status
npx prisma migrate status

# 2. Rollback last migration
npx prisma migrate resolve --rolled-back <migration-name>

# 3. Fix migration
# Edit migration file

# 4. Re-run
npx prisma migrate deploy

Post-Deployment
1. Smoke Tests
bash# Test authentication
curl -H "Authorization: Bearer <prod-key>" \
  https://api.mammochat.com/api/v1/test

# Test chat endpoint
curl -X POST https://api.mammochat.com/api/v1/chat \
  -H "Authorization: Bearer <prod-key>" \
  -H "Content-Type: application/json" \
  -d '\''{"message": "test", "patientPseudonym": "p_test"}'\''
2. Monitor Metrics

Check CloudWatch dashboards
Verify error rates < 1%
Confirm response times < 500ms (p95)
Review audit logs

3. Notify Team

Deployment complete
New version number
Any breaking changes
Monitoring links


Troubleshooting
High Memory Usage
bash# Check ECS metrics
aws ecs describe-services --cluster mammo-chat-prod --services api

# Scale up
aws ecs update-service \
  --cluster mammo-chat-prod \
  --service api \
  --desired-count 5
Database Connection Errors
bash# Check RDS status
aws rds describe-db-instances --db-instance-identifier mammo-chat-prod

# Check security groups
aws ec2 describe-security-groups --group-ids sg-xxxxx

# Test connection
psql $DATABASE_URL
High API Latency
bash# Check logs for slow queries
aws logs filter-pattern --log-group-name /ecs/mammo-chat-api \
  --filter-pattern "query" --start-time -5m

# Add database indexes
# Increase ECS task resources
# Enable caching

Maintenance Windows
Schedule monthly maintenance:

Dependency updates
Security patches
Database optimization
Log cleanup
Backup verification


Disaster Recovery
Backup Strategy
bash# Automated daily backups (RDS)
aws rds modify-db-instance \
  --db-instance-identifier mammo-chat-prod \
  --backup-retention-period 30 \
  --preferred-backup-window "03:00-04:00"

# MongoDB Atlas automated backups
# Configure in Atlas console: 30-day retention
Restore Procedure
bash# Restore RDS from snapshot
aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier mammo-chat-restored \
  --db-snapshot-identifier <snapshot-id>

# Restore MongoDB from Atlas backup
# Use Atlas console: Backup → Restore

Security
SSL/TLS
bash# ACM certificate
aws acm request-certificate \
  --domain-name api.mammochat.com \
  --validation-method DNS

# Add to load balancer
aws elbv2 add-listener \
  --load-balancer-arn <alb-arn> \
  --protocol HTTPS \
  --port 443 \
  --certificates CertificateArn=<cert-arn>
WAF Rules
bash# Create rate limiting rule
aws wafv2 create-rule-group \
  --name mammo-chat-rate-limit \
  --scope REGIONAL \
  --capacity 100 \
  --rules file://waf-rules.json
````

---

**For questions:** Contact DevOps team or see #deployment channel'

# ============================================
# Final message
# ============================================

echo ""
echo "═══════════════════════════════════════════════════════"
echo -e "${GREEN}✅ All documentation files generated successfully!${NC}"
echo "═══════════════════════════════════════════════════════"
echo ""
echo "📁 Files created:"
echo "   - README.md (project root)"
echo "   - docs/SETUP.md"
echo "   - docs/API.md"
echo "   - docs/SECURITY.md"
echo "   - docs/CONTRIBUTING.md"
echo "   - docs/DEPLOYMENT.md"
echo "   - src/app/api/v1/README.md"
echo "   - src/lib/README.md"
echo "   - src/middleware/README.md"
echo "   - scripts/README.md"
echo "   - __tests__/README.md"
echo "   - prisma/README.md"
echo ""
echo "🎯 Next steps:"
echo "   1. Review generated files"
echo "   2. Customize with your specific details"
echo "   3. Commit to git: git add docs/ && git commit -m 'Add documentation'"
echo "   4. Start building!"
echo ""
echo "💡 Tip: These docs work great with Claude Code!"
echo "   - Claude Code automatically reads README.md files"
echo "   - Combine with .claude/ context for maximum efficiency"
echo ""
````

Now save this as `generate-docs.sh` and run it:
````bash
# Save the script
chmod +x generate-docs.sh

# Run it
./generate-docs.sh
````

This will create:
- ✅ Root README.md with quick start
- ✅ Complete setup guide
- ✅ Full API reference
- ✅ Security guidelines
- ✅ Contributing guide
- ✅ Deployment guide
- ✅ README files in each major directory

All files are Claude Code optimized and immediately usable! 🚀