# Architecture

## Overview
{{One paragraph: what this project does and its primary technical approach}}

## Tech Stack
- **Language**: {{language}}
- **Framework**: {{framework}}
- **Database**: {{database if applicable}}
- **Key Dependencies**: {{list major dependencies}}

## Module Map

```
{{project-name}}/
├── {{module-a}}/    — {{responsibility}}
├── {{module-b}}/    — {{responsibility}}
├── {{shared}}/      — {{shared utilities, types, constants}}
└── {{config}}/      — {{configuration and setup}}
```

### {{module-a}}
{{What this module owns. What it exposes. What it should NOT do.}}

### {{module-b}}
{{What this module owns. What it exposes. What it should NOT do.}}

## Dependency Rules

Dependencies flow **downward only**:

```
UI / Controllers
    ↓
Services (business logic)
    ↓
Repositories (data access)
    ↓
Models / Schemas
```

### Allowed
- {{module-a}} → {{shared}}
- {{module-b}} → {{shared}}
- {{module-a}} → {{module-b}} (via service interface)

### Forbidden
- {{shared}} → any module (shared must not depend on specific modules)
- {{repo layer}} → {{service layer}} (lower layers cannot depend on upper layers)
- Direct database access from {{UI/controller layer}}

## Key Interfaces
{{List the critical interfaces/contracts that multiple modules depend on. These are the things that, if changed, break everything.}}

## Conventions
- {{Convention 1: e.g., "All API errors use ErrorResponse schema"}}
- {{Convention 2: e.g., "Database migrations are in db/migrations/ and must be reversible"}}
