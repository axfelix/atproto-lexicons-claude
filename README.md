# atproto-lexicons

A Claude Code plugin that installs and builds [AT Protocol](https://atproto.com/) Lexicon schemas for TypeScript projects using the [`@atproto/lex`](https://www.npmjs.com/package/@atproto/lex) CLI.

## What it does

When you're building a Bluesky bot, feed generator, or any AT Protocol app, you need to install Lexicon schemas and generate TypeScript types. This plugin automates that workflow:

- **Automatically determines** which lexicons you need based on your project
- **Detects** the correct `--importExt` flag from your project config (Next.js, ESM, CJS, bundler)
- **Runs** `lex install` and `lex build` with the right flags
- **Handles** re-runs with `--override` when adding new lexicons

## Installation

### From a local directory (for testing)

```bash
# Clone or download this plugin
git clone <repo-url> atproto-lexicons

# In Claude Code, add a local marketplace pointing to the parent directory
/plugin marketplace add ./path/to/parent-directory

# Install the plugin
/plugin install atproto-lexicons@<marketplace-name>
```

### From a Git marketplace

If this plugin is published in a marketplace repository:

```bash
/plugin marketplace add github-user/marketplace-repo
/plugin install atproto-lexicons@marketplace-repo
```

## Usage

### Automatic (model-invoked)

Just describe what you're building and Claude will use the skill automatically:

> "Set up the lexicons I need for a feed generator"

> "I'm building a bot that replies to mentions"

> "Add the app.bsky.feed.post lexicon to my project"

### Slash command

```
/atproto-lexicons:lex app.bsky.feed.post
/atproto-lexicons:lex app.bsky.feed.describeFeedGenerator app.bsky.feed.getFeedSkeleton
```

## Supported use cases

| Goal | Lexicons installed |
|---|---|
| Bot that posts | `app.bsky.feed.post` |
| Bot that replies to mentions | `app.bsky.feed.post`, `app.bsky.notification.listNotifications`, `app.bsky.feed.getPostThread` |
| Feed generator | `app.bsky.feed.describeFeedGenerator`, `app.bsky.feed.getFeedSkeleton` |
| Custom record app | Your custom NSID, e.g. `xyz.statusphere.status` |

## Prerequisites

- Node.js 18+
- The `@atproto/lex` CLI (the plugin installs it automatically if missing)

## Plugin structure

```
atproto-lexicons/
├── .claude-plugin/
│   └── plugin.json           # Plugin manifest
├── commands/
│   └── lex.md                # /atproto-lexicons:lex slash command
├── skills/
│   └── lex-setup/
│       ├── SKILL.md          # Model-invoked skill (auto-triggered)
│       └── scripts/
│           └── lex_setup.sh  # Automated install + build script
└── README.md
```

## License

MIT
