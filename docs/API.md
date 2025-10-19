# API Reference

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
  -d '{
    "message": "What is a mammogram?",
    "patientPseudonym": "p_abc123..."
  }'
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
  -d '{
    "patientId": "MRN-12345",
    "organizationId": "org_test"
  }'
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
  -d '{
    "pseudonym": "p_abc123..."
  }'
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
  -d '{"patientId": "MRN-12345", "organizationId": "org_test"}' \
  | jq -r '.pseudonym')

# 2. Send chat message
SESSION=$(curl -X POST http://localhost:3000/api/v1/chat \
  -H "Authorization: Bearer $CHAT_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"What is a mammogram?\", \"patientPseudonym\": \"$PSEUDONYM\"}" \
  | jq -r '.sessionId')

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
- Documentation: `/docs` folder
