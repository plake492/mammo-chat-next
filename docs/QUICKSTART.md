# Mammo.Chat - Quick Start Guide

Get the clinical trials ingestion system up and running in minutes.

## Prerequisites

- Node.js 18+
- PostgreSQL 15+
- MongoDB 7+ (for future chat features)

## 1. Environment Setup

Create `.env` file:

```bash
cp .env.example .env
```

Edit `.env` with your configuration:

```bash
# PostgreSQL connection
DATABASE_URL="postgresql://user:password@localhost:5432/mammo_chat?schema=public"

# MongoDB (optional for now)
MONGODB_URI="mongodb://localhost:27017/mammo_chat"

# Generate secrets
CRON_SECRET="$(openssl rand -base64 32)"
ENCRYPTION_KEY="$(openssl rand -hex 32)"
HMAC_SECRET="$(openssl rand -hex 32)"

# Application URL
APP_URL="http://localhost:3000"
```

## 2. Database Setup

Run Prisma migrations:

```bash
npm run prisma:migrate
```

This creates all tables:

- `clinical_trials` - Trial data
- `ingestion_logs` - Ingestion history
- `api_keys` - API authentication
- `identity_mappings` - Patient pseudonymization
- `audit_logs` - HIPAA compliance

## 3. Initial Data Ingestion

Run your first ingestion:

```bash
npm run ingest-trials -- --full
```

This will:

- Fetch all recruiting breast cancer trials from ClinicalTrials.gov
- Process and store them with relevance scores
- Take 20-30 minutes depending on API speed
- Store ~1,500-2,000 trials

**Expected output:**

```
=============================================================
Clinical Trial Ingestion
=============================================================
Mode: FULL
=============================================================

Starting full ingestion of breast cancer trials...
Fetching trials with status: RECRUITING
Processed batch: 100 trials (98 new, 2 updated)
...

=============================================================
RESULTS
=============================================================
Status: SUCCESS
Trials Processed: 1523
New Trials: 1521
Updated Trials: 2
Errors: 0
=============================================================

DATABASE STATISTICS
=============================================================
Total Trials in Database: 1523

Trials by Status:
  RECRUITING: 842
  NOT_YET_RECRUITING: 156
  ENROLLING_BY_INVITATION: 89
  ACTIVE_NOT_RECRUITING: 436
=============================================================
```

## 4. Start Development Server

```bash
npm run dev
```

Server starts at: http://localhost:3000

## 5. Test API Endpoints

### Search Trials

```bash
curl "http://localhost:3000/api/v1/trials?q=triple+negative&status=RECRUITING&limit=5"
```

### Get Specific Trial

```bash
curl "http://localhost:3000/api/v1/trials/NCT06637306"
```

### Get Statistics

```bash
curl "http://localhost:3000/api/v1/trials/stats"
```

## 6. Set Up Automated Ingestion

### Option A: GitHub Actions (Recommended for Production)

1. Add secrets to GitHub repository:
   - `CRON_SECRET` - Same as in your .env
   - `APP_URL` - Your production URL

2. Enable GitHub Actions workflow:
   - File: `.github/workflows/ingest-trials.yml`
   - Runs every 6 hours automatically

### Option B: Local Cron (Development)

Add to crontab:

```bash
# Run every 6 hours
0 */6 * * * cd /path/to/mammo-chat-next && npm run ingest-trials >> /var/log/trials-ingestion.log 2>&1
```

### Option C: Vercel Cron (if hosting on Vercel)

Add to `vercel.json`:

```json
{
  "crons": [
    {
      "path": "/api/v1/cron/ingest-trials",
      "schedule": "0 */6 * * *"
    }
  ]
}
```

## 7. Monitor Ingestion

View logs in Prisma Studio:

```bash
npm run prisma:studio
```

Navigate to `ingestion_logs` table to see:

- Ingestion status (SUCCESS/FAILURE)
- Trials processed
- Error messages
- Timestamps

## Common Commands

```bash
# Development
npm run dev                          # Start dev server
npm run build                        # Build for production
npm run start                        # Start production server

# Database
npm run prisma:migrate               # Run migrations
npm run prisma:studio                # Open Prisma Studio GUI
npm run prisma:generate              # Regenerate Prisma client

# Ingestion
npm run ingest-trials                # Incremental (last 24h)
npm run ingest-trials -- --full      # Full ingestion
npm run ingest-trials -- --hours=48  # Last 48 hours

# Testing
npm test                             # Run all tests
npm run lint                         # Run ESLint
```

## Troubleshooting

### "Cannot connect to database"

Check PostgreSQL is running:

```bash
# macOS
brew services start postgresql@15

# Linux
sudo systemctl start postgresql
```

Verify connection:

```bash
psql postgresql://user:password@localhost:5432/mammo_chat
```

### "Rate limit errors"

Normal! The ClinicalTrials.gov API limits to 50 req/min. The system automatically waits and retries.

### "No trials ingested"

Check:

1. Internet connection
2. ClinicalTrials.gov API status
3. Trial filtering (only breast cancer trials)
4. Logs: `npm run ingest-trials -- --hours=1`

### "Prisma client not found"

Regenerate:

```bash
npm run prisma:generate
```

## Next Steps

1. **API Key Authentication**: Implement secure M2M access
   - See: `docs/SECURITY.md`
   - Run: Generate API keys script

2. **Pseudonymization**: Set up patient identity mapping
   - See: `src/lib/pseudonymization.ts`
   - Configure: Encryption keys in `.env`

3. **Chat API**: Build AI-powered chat interface
   - See: `docs/API.md`
   - Connect: To trial search

4. **Monitoring**: Set up alerts and dashboards
   - Track ingestion failures
   - Monitor API usage
   - Alert on errors

## Resources

- [Clinical Trials Documentation](./CLINICAL_TRIALS.md)
- [API Documentation](./API.md)
- [Security Guide](./SECURITY.md)
- [Architecture Overview](./.claude/architecture.md)
- [ClinicalTrials.gov API](https://clinicaltrials.gov/data-api/api)

## Support

For issues or questions:

1. Check logs: `npm run prisma:studio`
2. Review documentation in `docs/`
3. Check GitHub issues
4. Contact team lead
