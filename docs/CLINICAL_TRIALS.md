# Clinical Trials Ingestion System

Continuous ingestion and management of breast cancer clinical trials from ClinicalTrials.gov.

## Overview

The clinical trials system automatically fetches, transforms, and stores breast cancer trial data from the official ClinicalTrials.gov API v2. It provides:

- **Continuous Ingestion**: Automated updates every 6 hours via GitHub Actions
- **Smart Filtering**: Only breast cancer-related trials are stored
- **Relevance Scoring**: Trials ranked by patient accessibility and relevance
- **Full-Text Search**: Query by condition, intervention, location, etc.
- **RESTful API**: Easy access for AI chat and external systems

## Architecture

```
┌─────────────────────┐
│ ClinicalTrials.gov  │
│      API v2         │
└──────────┬──────────┘
           │
           │ Fetch (50 req/min)
           ↓
┌─────────────────────┐
│   API Client        │
│  (Rate Limited)     │
└──────────┬──────────┘
           │
           │ Transform
           ↓
┌─────────────────────┐
│  Trial Transformer  │
│ (Parse + Score)     │
└──────────┬──────────┘
           │
           │ Upsert
           ↓
┌─────────────────────┐
│   PostgreSQL        │
│  (Indexed)          │
└─────────────────────┘
```

## Components

### 1. API Client (`src/lib/clinicalTrials/client.ts`)

Handles communication with ClinicalTrials.gov:

- Rate limiting (45 req/min to stay under 50 limit)
- Pagination support
- Error handling and retries
- Query building

**Example Usage:**

```typescript
import { clinicalTrialsClient } from '@/lib/clinicalTrials/client';

// Fetch recruiting trials
const response = await clinicalTrialsClient.fetchBreastCancerTrialsSince(new Date('2025-01-01'), [
  'RECRUITING',
  'NOT_YET_RECRUITING',
]);

// Fetch by NCT IDs
const trials = await clinicalTrialsClient.fetchTrialsByIds(['NCT06637306', 'NCT07209436']);
```

### 2. Transformer (`src/lib/clinicalTrials/transformer.ts`)

Converts API responses to database format:

- Date parsing (handles partial dates: YYYY, YYYY-MM, YYYY-MM-DD)
- Relevance scoring algorithm
- Breast cancer relevance detection
- JSON structure flattening

**Relevance Scoring Factors:**

- **Status** (0.3): RECRUITING > NOT_YET_RECRUITING > ENROLLING_BY_INVITATION
- **Phase** (0.2): PHASE4 > PHASE3 > PHASE2 > PHASE1
- **Enrollment Size** (0.2): 500+ > 200+ > 100+ > 50+
- **Location Count** (0.15): 20+ > 10+ > 5+
- **Recency** (0.15): <30 days > <90 days > <180 days

### 3. Ingestion Service (`src/lib/clinicalTrials/ingestion.ts`)

Orchestrates the data pipeline:

- Full ingestion (initial setup)
- Incremental ingestion (daily updates)
- Deduplication via NCT ID
- Logging and error tracking

**Methods:**

```typescript
import { trialIngestionService } from '@/lib/clinicalTrials/ingestion';

// Full ingestion (thousands of trials)
const result = await trialIngestionService.ingestAll();

// Incremental (last 24 hours)
const recent = await trialIngestionService.ingestRecent(24);

// Get statistics
const stats = await trialIngestionService.getStats();
```

## API Endpoints

### Search Trials

```
GET /api/v1/trials
```

**Query Parameters:**

| Parameter       | Type   | Description                               |
| --------------- | ------ | ----------------------------------------- |
| `q`             | string | Search query (title, summary, conditions) |
| `status`        | string | Filter by status (RECRUITING, etc.)       |
| `phase`         | string | Filter by phase (PHASE1, PHASE2, etc.)    |
| `minEnrollment` | number | Minimum enrollment count                  |
| `minRelevance`  | number | Minimum relevance score (0-1)             |
| `limit`         | number | Results per page (default: 20, max: 100)  |
| `offset`        | number | Pagination offset (default: 0)            |

**Example:**

```bash
curl "http://localhost:3000/api/v1/trials?q=triple+negative&status=RECRUITING&limit=10"
```

**Response:**

```json
{
  "success": true,
  "data": [
    {
      "id": "...",
      "nctId": "NCT06637306",
      "briefTitle": "Neoadjuvant Dupilumab, Pembrolizumab...",
      "overallStatus": "RECRUITING",
      "phase": ["EARLY_PHASE1"],
      "enrollmentCount": 15,
      "relevanceScore": 0.75,
      "locations": [...],
      ...
    }
  ],
  "pagination": {
    "total": 234,
    "limit": 10,
    "offset": 0,
    "hasMore": true
  }
}
```

### Get Trial by NCT ID

```
GET /api/v1/trials/:nctId
```

**Example:**

```bash
curl "http://localhost:3000/api/v1/trials/NCT06637306"
```

### Get Statistics

```
GET /api/v1/trials/stats
```

**Response:**

```json
{
  "success": true,
  "data": {
    "totalTrials": 1523,
    "byStatus": [
      { "status": "RECRUITING", "count": 842 },
      { "status": "NOT_YET_RECRUITING", "count": 156 }
    ],
    "recentIngestions": [...]
  }
}
```

## Automation

### GitHub Actions Workflow

Runs every 6 hours:

```yaml
# .github/workflows/ingest-trials.yml
schedule:
  - cron: '0 */6 * * *'
```

**Manual Trigger:**

1. Go to Actions tab in GitHub
2. Select "Ingest Clinical Trials"
3. Click "Run workflow"
4. Choose options (full vs incremental, hours back)

### Cron Endpoint

```
POST /api/v1/cron/ingest-trials
Authorization: Bearer <CRON_SECRET>
```

**Request Body:**

```json
{
  "fullIngestion": false,
  "hoursBack": 24
}
```

## Manual Ingestion

### Full Ingestion (First Time Setup)

```bash
npm run ingest-trials -- --full
```

This will:

- Fetch ALL breast cancer trials from ClinicalTrials.gov
- Filter by status: RECRUITING, NOT_YET_RECRUITING, ENROLLING_BY_INVITATION, ACTIVE_NOT_RECRUITING
- Process in batches with rate limiting
- Take 20-30 minutes depending on API response times

### Incremental Update

```bash
npm run ingest-trials              # Last 24 hours
npm run ingest-trials -- --hours=48  # Last 48 hours
```

## Database Schema

```sql
model ClinicalTrial {
  nctId             String   @unique  -- e.g., NCT06637306
  briefTitle        String
  officialTitle     String?
  overallStatus     String            -- RECRUITING, etc.
  phase             String[]          -- [PHASE1, PHASE2]
  studyType         String            -- INTERVENTIONAL, OBSERVATIONAL

  -- Descriptions
  briefSummary      Text?
  detailedDescription Text?

  -- Conditions
  conditions        String[]          -- ["Breast Cancer", "TNBC"]
  keywords          String[]

  -- Enrollment
  enrollmentCount   Int?
  enrollmentType    String?           -- ESTIMATED, ACTUAL

  -- Dates
  startDate         DateTime?
  completionDate    DateTime?
  lastUpdatePosted  DateTime?

  -- Eligibility
  eligibilityCriteria Text?
  sex               String?           -- ALL, MALE, FEMALE
  minimumAge        String?
  maximumAge        String?

  -- JSON Fields (flexible)
  locations         Json?             -- Array of location objects
  interventions     Json?             -- Array of drug/procedure info
  primaryOutcomes   Json?
  rawData           Json              -- Complete API response

  -- Relevance
  relevanceScore    Float?            -- 0.0 to 1.0

  -- Timestamps
  ingestedAt        DateTime @default(now())
  updatedAt         DateTime @updatedAt

  @@index([nctId])
  @@index([overallStatus])
  @@index([startDate])
}
```

## Environment Variables

```bash
# Required for cron authentication
CRON_SECRET="<random-secret>"

# Application URL (for GitHub Actions callback)
APP_URL="https://mammo-chat.example.com"
```

Generate secrets:

```bash
openssl rand -base64 32
```

## Testing

Run integration tests:

```bash
npm test -- src/lib/clinicalTrials
```

Test ingestion locally:

```bash
# Dry run (doesn't save to DB)
npm run ingest-trials -- --dry-run

# Test with small dataset
npm run ingest-trials -- --hours=1
```

## Monitoring

### Check Ingestion Logs

```bash
# View last 10 ingestions
curl "http://localhost:3000/api/v1/trials/stats" | jq '.data.recentIngestions'
```

### Check GitHub Actions

Navigate to: `https://github.com/<org>/<repo>/actions`

Look for:

- Green checkmarks (success)
- Red X (failure - check logs)

## Troubleshooting

### Rate Limit Errors

The client automatically handles rate limiting (50 req/min). If you see errors:

```
Rate limit reached. Waiting 35s...
```

This is normal. The system will resume automatically.

### Missing Trials

If trials aren't appearing:

1. Check relevance filtering: Are they breast cancer related?
2. Verify status: Only active/recruiting trials are ingested
3. Check logs: `npm run ingest-trials -- --hours=1`

### Database Issues

Reset and re-ingest:

```bash
# Clear all trials
npx prisma studio
# (Manually delete from clinical_trials table)

# Re-run full ingestion
npm run ingest-trials -- --full
```

## Future Enhancements

- [ ] Semantic search using embeddings
- [ ] Trial matching based on patient profile
- [ ] Email alerts for new relevant trials
- [ ] Geographic distance calculations
- [ ] Multi-language support
- [ ] Trial comparison tool

## Resources

- [ClinicalTrials.gov API Docs](https://clinicaltrials.gov/data-api/api)
- [API Migration Guide](https://clinicaltrials.gov/data-api/about-api/api-migration)
- [Search Query Syntax](https://clinicaltrials.gov/data-api/about-api/search-areas)
