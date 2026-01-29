# Claude-GLM Bridge

> Use Claude Code with Z.AI's GLM-4.7 API - a cost-effective alternative that doesn't interfere with your Claude Max subscription.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20WSL%20%7C%20Windows-blue)]()

## What is this?

**Claude-GLM Bridge** is a lightweight TUI wrapper that lets you run Claude Code powered by [Z.AI's GLM-4.7](https://z.ai) instead of Anthropic's API. It uses inline environment variables, so your existing Claude Max configuration remains untouched.

### Why use this?

- **Cost-effective**: GLM-4.7 is cheaper than Anthropic's API
- **Non-invasive**: Doesn't modify your `~/.claude/settings.json`
- **Simple**: One command to switch between Claude Max and Z.AI
- **Secure**: API key stored locally with restricted permissions

## GLM-4.7 Performance

| Benchmark | Score |
|-----------|-------|
| SWE-bench | 73.8% |
| SWE-bench Multilingual | 66.7% |
| Terminal Bench 2.0 | 41% |

## Installation

### Prerequisites

- [Claude Code](https://claude.ai/code) installed (`npm install -g @anthropic-ai/claude-code`)
- A Z.AI API key from [z.ai/subscribe](https://z.ai/subscribe)

### Linux / WSL (Bash)

```bash
# Clone the repository
git clone https://github.com/Achitokun14/GLM-to-Claude-script.git
cd GLM-to-Claude-script

# Make executable and install globally
chmod +x scripts/zai
sudo ln -sf "$(pwd)/scripts/zai" /usr/local/bin/zai
```

### Windows (PowerShell)

**Option 1 - Add to PowerShell profile:**
```powershell
# Clone the repository
git clone https://github.com/Achitokun14/GLM-to-Claude-script.git

# Add alias to profile
Add-Content $PROFILE "Set-Alias -Name zai -Value '$PWD\GLM-to-Claude-script\scripts\zai.ps1'"
```

**Option 2 - Add scripts folder to PATH:**
```powershell
$scriptsPath = "$PWD\GLM-to-Claude-script\scripts"
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";$scriptsPath", "User")
```

## Usage

```bash
zai           # Opens TUI menu
zai --direct  # Skip menu, launch Claude directly
zai --reset   # Reset saved API key
zai --help    # Show help
```

### First Run

On first run, you'll be prompted to enter your Z.AI API key. The key is:
- Stored locally in `~/.claude/zai_config` (Linux/WSL) or `~/.claude/zai_config.ps1` (Windows)
- Protected with restricted file permissions
- Never sent anywhere except Z.AI's API

### How It Works

| Command | Backend | Config |
|---------|---------|--------|
| `claude` | Claude Max | Your existing `~/.claude/settings.json` |
| `zai` | Z.AI GLM-4.7 | Inline environment variables (session only) |

The script sets these environment variables **only for the current session**:
- `ANTHROPIC_AUTH_TOKEN` - Your Z.AI API key
- `ANTHROPIC_BASE_URL` - Z.AI's API endpoint
- `API_TIMEOUT_MS` - Extended timeout for complex tasks

## Configuration

### Manual Setup (Alternative)

If you prefer not to use the TUI wrapper, you can configure per-project:

```bash
mkdir -p .claude && echo '{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "YOUR_KEY",
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
    "API_TIMEOUT_MS": "3000000"
  }
}' > .claude/settings.local.json
```

> **Note:** Add `.claude/settings.local.json` to your `.gitignore` to avoid committing secrets.

### Reset Configuration

```bash
zai --reset
```

This removes the saved API key. Your Claude Max settings are never affected.

## Security

- API keys are stored with `chmod 600` (Linux) or restricted ACL (Windows)
- Keys are never logged or transmitted except to Z.AI's API
- The script never modifies your main Claude configuration

## Troubleshooting

### "command not found: zai"
Make sure the script is in your PATH or the symlink was created correctly.

### "API key cannot be empty"
Run `zai --reset` and try again with a valid API key.

### Changes not taking effect
Close all Claude Code windows and open a new terminal.

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Z.AI](https://z.ai) for the GLM-4.7 API
- [Anthropic](https://anthropic.com) for Claude Code

## Links

- [Z.AI Developer Docs](https://docs.z.ai)
- [GLM-4.7 Blog Post](https://z.ai/blog/glm-4.7)
- [Claude Code Setup with Z.AI](https://docs.z.ai/scenario-example/develop-tools/claude)
