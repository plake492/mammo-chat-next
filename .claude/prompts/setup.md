# Setup Prompts for Claude Code

## Initial Project Setup

### Prompt: Create Project Structure

Create the complete project structure for Mammo.Chat:

Initialize Next.js with:

TypeScript
App Router
src/ directory
No Tailwind, no ESLint (we'll add later)

Create all necessary folders:

src/app/api/v1/{chat,trials,internal,admin,test}
src/{lib,middleware,services,types,utils}
scripts, tests/{unit,integration}, docs

Install dependencies:

@prisma/client, prisma, mongodb, axios, bcryptjs, node-cron
Dev: @types/\* for all libraries, jest, ts-jest

Initialize Prisma with PostgreSQL
Set up .gitignore properly

Show me each command and wait for confirmation.

### Prompt: Environment Setup

Set up environment configuration:

Create .env.local with all required variables (see .claude/project-context.md)
Generate PSEUDONYM_SECRET_KEY with openssl
Create .env.example (sanitized version)
Add package.json scripts for db operations

Show me the complete .env.local template.

[Add more setup prompts...]
