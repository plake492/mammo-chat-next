# Mammo.Chat™ - Project Context

## Project Overview

**Name:** Mammo.Chat  
**Type:** HIPAA-compliant breast cancer AI navigation API  
**Status:** Development (Week 1)  
**Architecture:** API-first, machine-to-machine, no user UI

## Technology Stack

- **Runtime:** Node.js 18+
- **Framework:** Next.js 14 (App Router, API routes only)
- **Language:** TypeScript (strict mode)
- **Databases:**
  - PostgreSQL 15+ (Prisma ORM) - metadata, auth, mappings
  - MongoDB 7+ - chat history (pseudonymous)
- **Auth:** Custom API key system (bcrypt, scopes, rate limiting)
- **Crypto:** HMAC-SHA256 + AES-256-GCM for pseudonymization

## Project Priorities (From Lead)

1. **API Key Authentication** - Secure M2M access (Week 1-2)
2. **Pseudonymization System** - Cryptographic patient mapping (Week 1-2)
3. **Clinical Trials Ingestion** - Automated cron from ClinicalTrials.gov (Week 3-4)

## Critical Security Rules

- ❌ NEVER store real patient IDs in MongoDB or shared DBs
- ✅ ALWAYS use pseudonyms (format: p\_{32-hex-chars})
- ✅ ALL PHI access MUST be audit logged
- ✅ API keys MUST be bcrypt hashed (never plaintext)
- ✅ Patient IDs MUST be AES-256-GCM encrypted at rest

## Key Concepts

### Pseudonymization

- **Pseudonym:** HMAC-SHA256(patientId) → p_abc123...
- **Encrypted ID:** AES-256-GCM(patientId) → stored in PostgreSQL
- **Identity Resolution:** Restricted to `identity:resolve` scope

### API Key Scopes

- `chat:read`, `chat:write` - Chat operations
- `trials:read` - Search trials
- `identity:map` - Create pseudonym mappings
- `identity:resolve` - Resolve pseudonym to real ID (RESTRICTED)
- `admin:*` - Admin operations

### Data Flow

Hospital EMR → API Key Auth → Pseudonymize → Store → AI → Response
↓
MongoDB (pseudonymous)
PostgreSQL (encrypted mapping)

## Current Status

- [x] Project initialized
- [x] Prisma schema created
- [ ] API key system (In Progress)
- [ ] Pseudonymization (Not Started)
- [ ] Chat API (Not Started)

## Active Blockers

None currently.

## Recent Decisions

- 2025-10-18: Chose monorepo over separate services (faster iteration)
- 2025-10-18: Using bcrypt for API keys (not JWT)
- 2025-10-18: MongoDB for chat history (flexible schema)

## Next Steps

1. Complete API key generation script
2. Implement authentication middleware
3. Build pseudonymization service
4. Create identity mapping endpoints
5. Build chat API

## Important Files

- `prisma/schema.prisma` - Complete database schema
- `src/lib/pseudonymization.ts` - Core crypto logic
- `src/middleware/apiAuth.ts` - Authentication
- `.env.example` - Required environment variables

## Testing Strategy

- Unit tests: Jest for isolated functions
- Integration tests: Full API flow testing
- Security tests: Penetration testing checklist
- Coverage target: 80%+

## Deployment

- **Development:** localhost:3000
- **Staging:** Railway (planned)
- **Production:** AWS (future)

Last Updated: 2025-10-18
