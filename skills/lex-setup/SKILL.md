---
name: lex-setup
description: >
  Install and build AT Protocol Lexicon schemas for TypeScript projects using the
  @atproto/lex CLI. Use when building Bluesky bots, feed generators, custom record apps,
  or any atproto TypeScript project that needs typed Lexicon schemas. Triggers on mentions
  of "lexicon", "lex install", "lex build", "@atproto/lex", Bluesky bot/feed development,
  or AT Protocol record types like app.bsky.feed.post or app.bsky.feed.getFeedSkeleton.
---

# AT Protocol Lexicon Setup

Install and build AT Protocol Lexicon schemas in TypeScript projects.

## Quick Reference

```bash
npm install -g @atproto/lex              # Install CLI globally (one-time)
lex install <nsid> [<nsid> ...]          # Download lexicon JSON to lib/lexicons/
lex build [--importExt=""] [--override]  # Generate TS types into src/lexicons/
```

## Workflow

### 1. Determine Required Lexicons

Analyze the user's code or goals to identify which Lexicon NSIDs are needed.

**Common combinations by use case:**

| Use case | Lexicons to install |
|---|---|
| Bot that posts | `app.bsky.feed.post` |
| Bot that replies to mentions | `app.bsky.feed.post` `app.bsky.notification.listNotifications` `app.bsky.feed.getPostThread` |
| Feed generator | `app.bsky.feed.describeFeedGenerator` `app.bsky.feed.getFeedSkeleton` |
| Custom record app | The custom NSID, e.g. `xyz.statusphere.status` |
| Social graph app | `app.bsky.graph.follow` `app.bsky.graph.getFollowers` `app.bsky.graph.getFollows` |

Other common lexicons: `app.bsky.feed.like`, `app.bsky.feed.repost`, `app.bsky.actor.getProfile`,
`app.bsky.feed.getTimeline`, `app.bsky.feed.getAuthorFeed`, `app.bsky.feed.defs`.

The CLI resolves dependencies automatically — installing `app.bsky.feed.post` also fetches
`app.bsky.feed.defs`, `com.atproto.repo.strongRef`, etc.

### 2. Determine --importExt

Inspect the project to choose the right `--importExt` value for `lex build`:

| Project type | --importExt value | Detection |
|---|---|---|
| **Next.js** (any) | `--importExt=""` | `next.config.{js,mjs,ts}` exists |
| **Bundler** (Vite, webpack, Parcel) | `--importExt=""` | `tsconfig.json` has `moduleResolution: "bundler"` |
| **ESM Node.js** | `--importExt=".js"` | `package.json` has `"type": "module"` |
| **Node16/NodeNext resolution** | `--importExt=".js"` | `tsconfig.json` has `moduleResolution: "node16"` or `"nodenext"` |
| **CommonJS** (default) | *(omit the flag)* | No `"type": "module"`, no bundler detected |

When unsure, check `next.config.*`, `tsconfig.json`, and `package.json`.

### 3. Run the Setup

Use the bundled script for automated detection and execution:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/skills/lex-setup/scripts/lex_setup.sh <project_dir> <lexicon1> [lexicon2 ...] [--import-ext <ext>] [--override]
```

Or run manually in the project directory:

```bash
cd <project_dir>
lex install app.bsky.feed.post
lex install app.bsky.feed.getFeedSkeleton
lex build --importExt=""       # adjust per project type
```

### 4. Verify Output

After running, confirm:
- Lexicon JSON files in `<project>/lib/lexicons/`
- Generated TypeScript types in `<project>/src/lexicons/`
- The project's `tsconfig.json` includes `src/` in compilation

### 5. Subsequent Runs

When adding lexicons to a project that already has generated types, pass `--override`:

```bash
lex install app.bsky.notification.listNotifications
lex build --override
```

## Key Packages

| Package | Purpose |
|---|---|
| `@atproto/lex` | Core client library + CLI (`lex install`, `lex build`) |
| `@atproto/lex-server` | Server routing for XRPC endpoints (feed generators) |
| `@atproto/lex-password-session` | Password-based auth sessions for bots |
| `@atproto/tap` | Real-time sync / indexing of AT Protocol records |
| `@atproto/syntax` | AT URI, NSID, handle parsing utilities |

## Import Patterns

Generated code uses namespace re-exports:

```typescript
import * as app from './lexicons/app.js'
import * as xyz from './lexicons/xyz.js'

// Creating records
import { Client } from '@atproto/lex'
const client = new Client(session)
await client.create(app.bsky.feed.post, { text: 'Hello!', createdAt: new Date().toISOString() })

// Calling queries
const res = await client.call(app.bsky.notification.listNotifications, { limit: 20 })

// Parsing/validating records
const record = xyz.statusphere.status.$parse(evt.record)

// Building typed objects (feed skeleton responses)
app.bsky.feed.defs.skeletonFeedPost.$build({ post: uri })

// Feed generator server
import { LexRouter, serviceAuth } from '@atproto/lex-server'
import { serve } from '@atproto/lex-server/nodejs'
const router = new LexRouter()
router.add(app.bsky.feed.describeFeedGenerator, { handler: (ctx) => ({ body: { ... } }) })
router.add(app.bsky.feed.getFeedSkeleton, { handler: (ctx) => ({ body: { feed: [...] } }) })
serve(router, { port: 3000 })
```
