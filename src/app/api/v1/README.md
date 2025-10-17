# API Routes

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
import { NextRequest, NextResponse } from 'next/server';
import { apiAuthMiddleware } from '@/middleware/apiAuth';
import { requireScopes } from '@/middleware/scopeCheck';

export async function POST(request: NextRequest) {
  // 1. Authenticate
  const authResult = await apiAuthMiddleware(request);
  if (authResult) return authResult;
  
  // 2. Check scopes
  const scopeResult = await requireScopes(request, ['required:scope']);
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
  -d '{"key": "value"}'
```
