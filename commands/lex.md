---
description: Install and build AT Protocol Lexicons into the current project. Pass lexicon NSIDs as arguments, e.g. /atproto-lexicons:lex app.bsky.feed.post app.bsky.feed.getFeedSkeleton
---

The user wants to install AT Protocol Lexicon schemas. The arguments contain the lexicon NSIDs to install.

**Arguments:** $ARGUMENTS

Follow these steps:

1. Identify the lexicon NSIDs from the arguments. If none were provided, ask the user which lexicons they need. Refer to the lex-setup skill for common combinations by use case.

2. Determine the current project directory and inspect it for:
   - `next.config.{js,mjs,ts}` → Next.js → use `--importExt=""`
   - `tsconfig.json` `moduleResolution` → `"bundler"` means `--importExt=""`, `"node16"`/`"nodenext"` means `--importExt=".js"`
   - `package.json` `"type": "module"` → `--importExt=".js"`
   - Otherwise default to `--importExt=".js"`

3. Check if `src/lexicons/` already exists (meaning this is a re-run). If so, add `--override` to the build step.

4. Run the setup script:
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/skills/lex-setup/scripts/lex_setup.sh" . <lexicons> [--import-ext <ext>] [--override]
   ```

5. Verify the output files were created in `lib/lexicons/` and `src/lexicons/`.

6. Show the user the import statement they'll need, e.g.:
   ```typescript
   import * as app from './lexicons/app.js'
   ```
