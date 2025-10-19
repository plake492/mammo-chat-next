# Scripts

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
```

## Creating New Scripts

1. Create TypeScript file in `scripts/`
2. Add to `package.json` scripts section
3. Use existing patterns (Prisma client, error handling)
4. Document usage here
