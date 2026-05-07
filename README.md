# League Claude Plugin Marketplace

This repository is a multi-plugin Claude marketplace. Plugins live under `plugins/`, and the root `.claude-plugin/marketplace.json` registers which ones Claude can install.

## Available plugins

| Plugin | Source | What it does |
|---|---|---|
| `ua-framework` | `plugins/ua-framework/` | A three-stage AI-assisted framework that guides students from idea discovery to specification and wireframes. |

## Install

Add this marketplace:

```bash
claude plugin marketplace add <owner>/<repo>
```

Then install a plugin from it:

```bash
claude plugin install ua-framework@<marketplace-name>
```

## Repository layout

```text
.claude-plugin/marketplace.json
plugins/
	ua-framework/
		.claude-plugin/plugin.json
		AGENTS.md
		commands/
		skills/
```

Add future plugins as new directories under `plugins/`, then register each one in `.claude-plugin/marketplace.json`.

## License

MIT — see LICENSE.
