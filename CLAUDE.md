# Project guidance

## Path mappings

- `<root>` is the project root.
- `<runtime>` is this agent's native guidance directory.

## AI instructions

Follow all baseline guidelines in your runtime guidance directory for every applicable task. Guidelines and matching
rules are requirements.

## Project rules

Before planning or creating or editing files:

1. Read `<runtime>/rules/index.md`, when present.
2. Read every rule file whose path globs match the files in scope.
3. Search `<runtime>/rules/` for relevant domain, operation, and task keywords to find rules that path matching alone
   may miss.
4. Follow all applicable rules before proceeding.

Where guidelines and rules leave a choice open, find and follow a matching project pattern. Existing patterns do not
override these requirements.

Canonical skill sources live in `<runtime>/skills/`.

## Maintaining guidance

Edit guidance under the tracked `<root>/ai` directory, never its generated copies.
Run `make publish` after changing guidance when you need to refresh them through the supported Docker runtime.
The publisher owns and replaces its mapped runtime directories.
