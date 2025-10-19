# Testing

## Structure

```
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
import { PseudonymizationService } from '@/lib/pseudonymization';

describe('PseudonymizationService', () => {
  it('generates consistent pseudonyms', () => {
    const p1 = PseudonymizationService.generatePseudonym('MRN-12345');
    const p2 = PseudonymizationService.generatePseudonym('MRN-12345');
    expect(p1).toBe(p2);
  });
});
Integration Test Example
typescript// __tests__/integration/chat-flow.test.ts
import { POST as chatPost } from '@/app/api/v1/chat/route';

describe('Chat Flow', () => {
  it('completes full chat flow', async () => {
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
Scheduled daily runs
```
