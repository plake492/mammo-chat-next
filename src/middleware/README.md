# Middleware

Request processing middleware for authentication, authorization, and validation.

## Files

### `apiAuth.ts`
API key authentication middleware.

**Usage:**
```typescript
import { apiAuthMiddleware } from '@/middleware/apiAuth';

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
import { requireScopes } from '@/middleware/scopeCheck';

export async function POST(request: NextRequest) {
  await apiAuthMiddleware(request);
  
  const scopeResult = await requireScopes(request, ['chat:write']);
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
5. Add tests in `__tests__/middleware/`
