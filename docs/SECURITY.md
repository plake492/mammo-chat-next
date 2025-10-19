# Security Guidelines

## Overview

Mammo.Chat handles Protected Health Information (PHI) and must comply with HIPAA regulations. This document outlines security practices and requirements.

---

## HIPAA Compliance

### Technical Safeguards

✅ **Encryption at Rest**

- PostgreSQL: Database-level encryption
- MongoDB: Cluster encryption enabled
- Patient IDs: AES-256-GCM encrypted before storage

✅ **Encryption in Transit**

- TLS 1.3 for all API connections
- HTTPS enforced in production
- No unencrypted data transmission

✅ **Access Control**

- API key authentication (bcrypt hashed)
- Scope-based authorization
- Rate limiting per API key
- Automatic session timeout (15 min inactivity)

✅ **Audit Logging**

- All PHI access logged
- Immutable audit trail
- IP address and API key tracking
- 7-year retention (HIPAA requirement)

---

## Pseudonymization

### How It Works

**Patient ID → Pseudonym:**

```
Real ID: "MRN-12345"
   ↓ HMAC-SHA256 with SECRET_KEY
Pseudonym: "p_a1b2c3d4e5f6789012345678901234"
```

**Storage:**

- Pseudonym stored in MongoDB (chat history)
- Real ID encrypted (AES-256-GCM) and stored in PostgreSQL
- Mapping requires `identity:resolve` scope to access

### Key Properties

✅ **Deterministic** - Same ID always produces same pseudonym
✅ **One-Way** - Cannot reverse without SECRET_KEY
✅ **Unlinkable** - Different IDs produce different pseudonyms
✅ **Auditable** - All identity resolutions logged

---

## API Key Security

### Generation

```bash
# Keys are 64 random hex characters
sk_live_a1b2c3d4e5f6...

# Stored as bcrypt hash (never plaintext)
$2b$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy
```

### Best Practices

✅ **DO:**

- Generate separate keys for each integration
- Use different keys for dev/staging/prod
- Rotate keys quarterly
- Revoke unused keys immediately
- Store keys in secure vault (not code)

❌ **DON'T:**

- Commit keys to version control
- Share keys between environments
- Use keys in client-side code
- Log keys in application logs
- Send keys via unencrypted channels

### Scope Assignment

**Principle of Least Privilege:**

- Only grant necessary scopes
- Use specific scopes, not wildcards
- Regularly audit scope usage

**Example:**

```bash
# ❌ Bad: Too permissive
scopes: ["admin:*"]

# ✅ Good: Specific permissions
scopes: ["chat:read", "chat:write", "trials:read"]
```

---

## Data Storage Rules

### PostgreSQL (Metadata)

✅ **Can Store:**

- Encrypted patient IDs
- Pseudonyms
- API keys (hashed)
- Audit logs
- System configuration

❌ **Cannot Store:**

- Real patient IDs (must be encrypted)
- Plaintext API keys
- Unencrypted PHI

### MongoDB (Chat History)

✅ **Can Store:**

- Pseudonyms only
- Chat messages (de-identified)
- Session data (no PII)

❌ **Cannot Store:**

- Real patient IDs
- Names, addresses, phone numbers
- Medical record numbers
- Any identifiable information

---

## Incident Response

### If API Key Compromised

1. **Immediate Actions:**

   ```bash
   # Revoke the key
   npm run revoke-key <KEY_ID>

   # Review audit logs
   npm run audit-logs --key-id <KEY_ID>
   ```

2. **Investigation:**
   - Check API usage logs for suspicious activity
   - Identify what data was accessed
   - Determine compromise scope

3. **Notification:**
   - Alert security team
   - Notify affected organizations
   - Document incident

### If SECRET_KEY Compromised

⚠️ **CRITICAL INCIDENT**

1. **Immediate Actions:**
   - Rotate SECRET_KEY immediately
   - Regenerate all pseudonyms
   - Audit all identity resolutions
2. **Investigation:**
   - How was key exposed?
   - Was any PHI accessed?
   - Review all audit logs

3. **Reporting:**
   - File HIPAA breach report (if PHI accessed)
   - Notify affected parties
   - Implement additional controls

---

## Security Checklist

### Development

- [ ] `.env.local` in `.gitignore`
- [ ] No hardcoded credentials in code
- [ ] All secrets in environment variables
- [ ] Proper error handling (no data leakage)
- [ ] Input validation on all endpoints

### Testing

- [ ] Unit tests for crypto functions
- [ ] Integration tests for auth flow
- [ ] Security tests for common vulnerabilities
- [ ] Penetration testing before production

### Deployment

- [ ] HTTPS/TLS 1.3 enforced
- [ ] Secrets in secure vault (AWS Secrets Manager)
- [ ] Database backups encrypted
- [ ] Monitoring and alerting configured
- [ ] Incident response plan documented

### Operations

- [ ] Regular security audits (quarterly)
- [ ] Key rotation schedule (90 days)
- [ ] Audit log reviews (monthly)
- [ ] Vulnerability scanning (weekly)
- [ ] Dependency updates (monthly)

---

## Vulnerability Reporting

**DO NOT** create public GitHub issues for security vulnerabilities.

**Instead:**

1. Email: security@mammochat.com
2. Include: Description, steps to reproduce, impact
3. Allow 48 hours for initial response
4. Coordinated disclosure after patch

---

## Compliance Certifications

### Current Status

- [ ] HIPAA Risk Assessment (In Progress)
- [ ] Penetration Testing (Scheduled)
- [ ] SOC 2 Type II (Planned)

### Required BAAs

- [x] AWS (Infrastructure)
- [x] MongoDB Atlas (Database)
- [ ] Auth0 (If used)
- [ ] core.heysol.ai (AI Provider)

---

## Additional Resources

- [HIPAA Security Rule](https://www.hhs.gov/hipaa/for-professionals/security/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)

---

**Last Updated:** 2025-10-18
**Next Review:** 2026-01-18
