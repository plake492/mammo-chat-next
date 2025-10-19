# Postman Collection - Setup Guide

## Import Collection

1. Open Postman
2. Click "Import" (top left)
3. Drag `mammo-chat-collection.json` into the import window
4. Click "Import"

## Import Environment

1. Click "Environments" (left sidebar)
2. Click "Import"
3. Drag `mammo-chat-environment.json` into the import window
4. Click "Import"

## Configure Environment

1. Select "Mammo.Chat - Local Development" environment (top right dropdown)
2. Click the eye icon → "Edit"
3. Update these values:
   - `api_key`: Your default API key (from `npm run generate-key`)
   - `api_key_mapping`: API key with `identity:map` scope
   - `api_key_resolve`: API key with `identity:resolve` scope

**To generate keys with specific scopes (coming soon):**

```bash
# For now, all keys have default scopes
npm run generate-key "Postman Testing"
npm run generate-key "Postman Mapping"
npm run generate-key "Postman Resolver"
```

## Test Order

### Quick Test

Run these in order to verify everything works:

1. **Health Check (With Auth)** - Verify API key works
2. **Create Patient Mapping** - Creates a pseudonym
3. **Send First Message** - Starts a chat session
4. **Send Follow-up Message** - Continues conversation

### Complete Flow Test

The "Complete Flow Test" folder runs all steps automatically:

1. Creates patient mapping
2. Starts chat session
3. Sends follow-up message
4. Resolves identity back to patient ID

Use "Run Collection" → Select "Complete Flow Test" folder

## Variables

The collection automatically saves these between requests:

- `pseudonym` - Created by "Create Patient Mapping"
- `session_id` - Created by "Send First Message"
- `flow_pseudonym` - Used in Complete Flow Test
- `flow_session_id` - Used in Complete Flow Test

## Troubleshooting

### 401 Unauthorized

- Check your API key is correct in environment
- Verify key starts with `sk_live_` or `sk_test_`
- Generate new key: `npm run generate-key "Test"`

### 403 Forbidden

- API key doesn't have required scope
- Generate key with appropriate scopes (feature coming)

### Connection Refused

- Is the server running? (`npm run dev`)
- Check `base_url` in environment (should be `http://localhost:3000`)

### Pseudonym Not Found

- Run "Create Patient Mapping" first
- Check `pseudonym` variable is set (hover over variable name)

## Running Tests

### Run Entire Collection

1. Click "Collections" (left sidebar)
2. Click "..." next to "Mammo.Chat API"
3. Click "Run collection"
4. Click "Run Mammo.Chat API"

### Run Single Folder

1. Click "..." next to folder name
2. Click "Run folder"

### View Test Results

- Green checkmarks = passing tests
- Red X = failing tests
- Click on request to see detailed test results

## Collection Structure

```
Mammo.Chat API
├── Health & Authentication
│   ├── Health Check (No Auth) - Should fail
│   ├── Health Check (With Auth) - Should succeed
│   └── Health Check (Invalid Key) - Should fail
├── Identity Management
│   ├── Create Patient Mapping
│   ├── Create Mapping (Duplicate)
│   ├── Resolve Identity
│   └── Resolve Identity (Invalid)
├── Chat
│   ├── Send First Message
│   ├── Send Follow-up Message
│   ├── Chat Without Pseudonym - Should fail
│   └── Chat With Invalid Pseudonym - Should fail
├── Security & Edge Cases
│   ├── Missing Authorization Header
│   ├── Malformed Authorization Header
│   ├── Wrong Key Format
│   └── Rate Limit Test
└── Complete Flow Test
    ├── 1. Create Patient Mapping
    ├── 2. Start Chat Session
    ├── 3. Continue Conversation
    └── 4. Resolve Identity
```

## Tips

1. **Use Collection Runner** for automated testing
2. **Check Console** for debugging output
3. **Variables auto-save** between requests
4. **Tests auto-verify** responses
5. **Pre-request scripts** log useful info

## Example Test Run

```
1. Select environment: "Mammo.Chat - Local Development"
2. Run: Health Check (With Auth)
   ✓ Status code is 200
   ✓ Response has success message
   ✓ API key has correct structure

3. Run: Create Patient Mapping
   ✓ Status code is 200
   ✓ Response has pseudonym
   → Saved pseudonym: p_abc123...

4. Run: Send First Message
   ✓ Status code is 200
   ✓ Response has session ID and message
   ✓ Is new session
   → Saved session ID: session_p_abc123_1234567890

5. Run: Send Follow-up Message
   ✓ Status code is 200
   ✓ Same session ID returned
   ✓ Not a new session
```

## Production Environment

To test against staging/production:

1. Duplicate environment
2. Rename to "Mammo.Chat - Production"
3. Update `base_url` to production URL
4. Update API keys to production keys
5. ⚠️ Be careful with production data!
