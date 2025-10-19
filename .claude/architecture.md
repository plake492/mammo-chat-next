# System Architecture

## High-Level Architecture

┌─────────────────────────────────────────┐
│ External Systems │
│ - ClinicalTrials.gov │
│ - Hospital EMR Systems │
│ - AI Provider (core.heysol.ai) │
└──────────────┬──────────────────────────┘
│
↓
┌─────────────────────────────────────────┐
│ Mammo.Chat Backend │
│ │
│ ┌────────────────────────────────┐ │
│ │ API Gateway (Next.js) │ │
│ │ - API Key Auth │ │
│ │ - Rate Limiting │ │
│ │ - Audit Logging │ │
│ └────────────┬───────────────────┘ │
│ │ │
│ ┌────────────▼───────────────────┐ │
│ │ Services │ │
│ │ - Pseudonymization │ │
│ │ - Chat History │ │
│ │ - Trial Ingestion │ │
│ └────────────┬───────────────────┘ │
│ │ │
│ ┌────────────▼───────────────────┐ │
│ │ Data Layer │ │
│ │ - PostgreSQL (metadata) │ │
│ │ - MongoDB (chat history) │ │
│ └────────────────────────────────┘ │
└─────────────────────────────────────────┘

## API Routes Structure

/api/v1/
├── test # GET - Health check
├── chat # POST - Send chat message
├── trials/
│ ├── search # GET - Search trials
│ └── [nctId] # GET - Get specific trial
├── internal/
│ ├── map-identity # POST - Create pseudonym
│ └── resolve-identity # POST - Resolve pseudonym
└── admin/
├── api-keys # CRUD - Manage API keys
└── usage # GET - View usage stats

## Database Schemas

### PostgreSQL (Metadata & Security)

- `ApiKey` - API key authentication
- `ApiKeyUsage` - Request logging
- `Organization` - Multi-tenant support
- `PatientMapping` - Pseudonym ↔ Encrypted ID
- `ClinicalTrial` - Trial metadata
- `AuditLog` - HIPAA audit trail
- `SystemConfig` - App configuration

### MongoDB (Chat Data - Pseudonymous)

Collection: `chat_sessions`

```json
{
  "_id": "session_p_abc123_1234567890",
  "pseudonym": "p_abc123...",
  "messages": [
    {
      "role": "user",
      "content": "What is a mammogram?",
      "timestamp": "2025-10-18T12:00:00Z"
    }
  ],
  "contextWindow": [...],
  "createdAt": "2025-10-18T12:00:00Z",
  "updatedAt": "2025-10-18T12:05:00Z"
}
```

## Security Layers

1. **Network:** HTTPS/TLS 1.3
2. **Authentication:** API Key (bcrypt hashed)
3. **Authorization:** Scope-based permissions
4. **Rate Limiting:** Per API key (configurable)
5. **Pseudonymization:** HMAC-SHA256
6. **Encryption:** AES-256-GCM (at rest)
7. **Audit Logging:** All PHI access logged

## Data Flow: Chat Request

EMR sends: POST /api/v1/chat
Headers: Authorization: Bearer sk*live*...
Body: { message, patientPseudonym, sessionId? }
apiAuthMiddleware validates key

Check format
Verify bcrypt hash
Check rate limit
Log usage

Get/Create session

MongoDB: Find or create session
PostgreSQL: Track in ChatSession table

Save user message (MongoDB)
Get context window (last 10 messages)
Send to AI (core.heysol.ai)
Save AI response (MongoDB)
Update session (PostgreSQL)
Create audit log (PostgreSQL)
Return: { sessionId, message }

## Deployment Architecture

### Development

- Local: localhost:3000
- PostgreSQL: Railway
- MongoDB: MongoDB Atlas

### Production (Future)

- Compute: AWS ECS Fargate
- Database: AWS RDS (PostgreSQL)
- MongoDB: MongoDB Atlas (HIPAA tier)
- Load Balancer: AWS ALB
- Monitoring: CloudWatch + Sentry
