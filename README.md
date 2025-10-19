# Mammo.Chat™

> HIPAA-compliant AI-powered breast cancer navigation API

## 🎯 Overview

Mammo.Chat is an API-first platform that provides breast cancer patients with AI-guided navigation through screening, diagnosis, and treatment options, sourced from trusted medical resources.

**Key Features:**

- 🔐 API key authentication with scope-based permissions
- 🔒 Cryptographic pseudonymization for patient privacy (HIPAA compliant)
- 🤖 AI-powered chat with context awareness
- 🔬 Automated clinical trials matching
- 📊 Comprehensive audit logging

## 🏗️ Architecture

- **Backend:** Next.js 14 (API Routes only, TypeScript)
- **Databases:** PostgreSQL (Prisma ORM), MongoDB
- **Auth:** Custom API key system (bcrypt, scopes, rate limiting)
- **Security:** HMAC-SHA256 pseudonymization + AES-256-GCM encryption

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- PostgreSQL 15+ (or Railway account)
- MongoDB 7+ (or MongoDB Atlas account)

### Installation

```bash
# Clone repository
git clone <repo-url>
cd mammo-chat

# Install dependencies
npm install

# Set up environment
cp .env.example .env.local
# Edit .env.local with your database credentials

# Generate pseudonymization key
openssl rand -hex 32  # Copy to PSEUDONYM_SECRET_KEY in .env.local

# Set up database
npx prisma migrate dev --name init
npx prisma generate

# Start development server
npm run dev
```

### Generate Your First API Key

```bash
npm run generate-key "Development Testing"
# Save the key it outputs!
```

### Test Authentication

```bash
curl -H "Authorization: Bearer YOUR_KEY" \
  http://localhost:3000/api/v1/test
```

## 📚 Documentation

- [Setup Guide](docs/SETUP.md) - Detailed setup instructions
- [API Reference](docs/API.md) - Complete API documentation
- [Security Guide](docs/SECURITY.md) - Security best practices
- [Deployment Guide](docs/DEPLOYMENT.md) - Production deployment
- [Contributing](docs/CONTRIBUTING.md) - How to contribute

## 🧪 Testing

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Run with coverage
npm run test:coverage
```

## 🔑 Available Scripts

```bash
npm run dev              # Start development server
npm run build            # Production build
npm run start            # Start production server

npm run db:generate      # Generate Prisma client
npm run db:migrate       # Run database migrations
npm run db:studio        # Open Prisma Studio

npm run generate-key     # Generate API key
npm run type-check       # Check TypeScript errors
```

## 🏥 HIPAA Compliance

This system implements:

- ✅ Encryption at rest and in transit
- ✅ Pseudonymization of all patient data
- ✅ Comprehensive audit logging
- ✅ Access control with API scopes
- ✅ Rate limiting

See [SECURITY.md](docs/SECURITY.md) for details.

## 📊 Project Status

**Current Phase:** Development (Week 1)

- [x] Project setup
- [x] Database schema
- [ ] API key authentication (In Progress)
- [ ] Pseudonymization system
- [ ] Chat API
- [ ] Clinical trials ingestion

## 🤝 Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for guidelines.

## 📄 License

[License Type] - See LICENSE file

## 🙏 Acknowledgments

- Built with support from iCORP
- AI provided by core.heysol.ai
- Trusted sources: BreastCancer.org, Komen.org

---

**Need help?** Check the [docs](docs/) folder or contact the team.
