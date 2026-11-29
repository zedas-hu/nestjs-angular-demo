# Chinook Database Demo

A full-stack demo application built with Angular and NestJS, using the [Chinook sample database](https://www.sqlitetutorial.net/sqlite-sample-database/) in SQLite. It demonstrates common frontend and backend development techniques through a music catalog for browsing tracks and albums.

## What this project demonstrates

### Angular frontend

- A feature-oriented Angular application with standalone components and lazy-loaded routes.
- Reactive UI state with signals, computed values, and Angular resources.
- Signal-based forms with client-side validation for creating albums and tracks.
- Runtime language switching between English and Hungarian. The selected language is saved in browser storage.
- Light and dark themes, also saved in browser storage.
- Track search across track, album, and artist names.
- Server-side pagination (10 tracks per page) and sorting by track, album, artist, genre, composer, or media type.
- Album browsing and details, plus localized validation and API error messages.

### NestJS backend

- REST endpoints backed by TypeORM and SQLite.
- Request and response DTOs with request validation.
- Server-side pagination, sorting, and filtering for the track catalog.
- Operations for creating and deleting catalog data.
- HTTP session handling and an interceptor that guards data-changing requests.
- Backend tests for services, controllers, validation, and session handling.

## Data model in scope

This demo focuses on the following six Chinook tables:

| Table | Role in the application |
| --- | --- |
| `tracks` | The catalog's songs, including their album, genre, media type, composer, duration, and price. |
| `albums` | Album titles and their artist; albums contain tracks. |
| `artists` | Artist names associated with albums. |
| `genres` | Genre labels associated with tracks. |
| `media_types` | Media format labels associated with tracks. |
| `employees` | Employee records used as the available identities in the demo sign-in flow. |

Other tables in the full Chinook database are outside the scope of this README.

## Shared API contract

The frontend and backend use the same communication types. The `shared/` workspace package (`@demo/shared`) defines the request, response, and record interfaces (for example `TrackRecord`, `AlbumCreateRequest`, `PagedModel<T>`, `ProblemDetail`, and `CurrentUser`) in `shared/src/interfaces.ts`. Both the NestJS controllers/services and the Angular services import these types, so the API contract is defined once and checked by TypeScript on both sides. The package contains only types and constants, so it adds no runtime dependencies to either application.

## Sign-in and write access

You must sign in to create an album, create or edit a track, or delete an album or track. The backend checks the session for data-changing requests.

Sign-in is **symbolic and for demonstration only**: choose an employee from the list; no password is requested. This is not real authentication and must not be treated as production security.

## Run locally

Requirements: Node.js 24 and npm 12.

From the repository root, install the npm workspace dependencies:

```bash
npm install
```

Prepare the demo with the setup script. It creates `backend/.env` from `backend/.env.example` with a generated `SESSION_SECRET`, and copies the seed database `database/seed/chinook.db` to `database/data/chinook.db`:

```powershell
.\setup-demo.ps1
```

The script is safe to rerun. An existing `backend/.env` keeps its valid secret, and an existing `database/data/chinook.db` is kept. Options:

- `-Force` regenerates `SESSION_SECRET`, which invalidates existing login sessions.
- `-ResetDatabase` restores the database from the seed and discards local data changes. Stop the backend first.

To do it by hand (also on macOS/Linux), copy `backend/.env.example` to `backend/.env`, set `SESSION_SECRET` to at least 32 characters, and copy the seed database to `database/data/chinook.db`. `backend/.env` contains `DB_URL` and `SESSION_SECRET`. Both `backend/.env` and `database/data/chinook.db` are git-ignored, so keep the secret and the database out of the repository. The backend loads `backend/.env` from its own directory when started through npm, so no shell variables are needed. Then start both the NestJS backend and the Angular development server:

```bash
npm run dev
```

Open the frontend at [http://localhost:4200](http://localhost:4200). Its development proxy forwards `/api` requests to the backend on port `8080`.

## Run with Docker Compose

Compose reads `SESSION_SECRET` from the same `backend/.env` file and mounts `database/data` into the backend container, so run the setup script first as described in [Run locally](#run-locally). Then run:

```bash
docker compose up --build
```

The application is available at [http://localhost:8080](http://localhost:8080). Compose mounts `database/data` into the backend container and configures the SQLite database URL.

After the first build, `npm run docker:up` starts the stack in the background and `npm run docker:down` stops it.

The backend trusts `X-Forwarded-*` headers only from the addresses listed in `TRUSTED_PROXIES`. It is empty by default, which is correct for this stack. If you put your own proxy in front of the frontend container, add its address to `backend/.env`.

## Tests

Run the frontend and backend test suites from the repository root with:

```bash
npm test
```

The suites can also be run individually with `npm run frontend:test`,
`npm run backend:test`.

Run the Bruno REST API tests separately:

```bash
npm run bruno:test
```

## Main technologies

- **Frontend:** Angular 22, TypeScript, Signal Forms
- **Backend:** NestJS 12, Fastify, TypeORM
- **Database:** SQLite
