# Core Libraries

Shared utilities and services used throughout the application.

## Files

### `prisma.ts`
PostgreSQL client singleton.

```typescript
import { prisma } from '@/lib/prisma';

const users = await prisma.user.findMany();
```

### `mongodb.ts`
MongoDB client singleton.

```typescript
import clientPromise from '@/lib/mongodb';

const client = await clientPromise;
const db = client.db('mammo_chat');
```

### `pseudonymization.ts`
Cryptographic pseudonymization service.

```typescript
import { PseudonymizationService } from '@/lib/pseudonymization';

// Generate pseudonym (deterministic)
const pseudonym = PseudonymizationService.generatePseudonym('MRN-12345');
// Returns: p_abc123...

// Encrypt patient ID
const encrypted = PseudonymizationService.encrypt('MRN-12345');

// Decrypt
const decrypted = PseudonymizationService.decrypt(encrypted);

// Validate format
const isValid = PseudonymizationService.isValidPseudonym('p_abc123...');
```

### `chat-history.ts`
MongoDB chat history management.

```typescript
import { chatHistoryService } from '@/lib/chat-history';

// Create session
const sessionId = await chatHistoryService.createSession('p_abc123...');

// Add message
await chatHistoryService.addMessage(sessionId, {
  role: 'user',
  content: 'Hello',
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
import { sendChatMessage } from '@/lib/ai-client';

const response = await sendChatMessage({
  sessionId: 'session_123',
  messages: contextWindow
});
```

## Testing

```bash
# Test individual library
npm test src/lib/pseudonymization.test.ts

# Test all libraries
npm test src/lib
```
