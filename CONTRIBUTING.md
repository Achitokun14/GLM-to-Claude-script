# Contributing to Claude-GLM Bridge

Thank you for your interest in contributing! This document provides guidelines for contributing to this project.

## How to Contribute

### Reporting Bugs

1. Check if the issue already exists in [GitHub Issues](https://github.com/Achitokun14/GLM-to-Claude-script/issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - Your environment (OS, shell version, Claude Code version)

### Suggesting Features

1. Open an issue with the `enhancement` label
2. Describe the feature and its use case
3. Explain why it would benefit users

### Submitting Changes

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Make your changes
4. Test on both Bash and PowerShell if applicable
5. Commit with clear messages (`git commit -m "Add: feature description"`)
6. Push to your fork (`git push origin feature/my-feature`)
7. Open a Pull Request

## Code Guidelines

### Bash Script (zai)

- Use `#!/bin/bash` shebang
- Quote variables to prevent word splitting
- Use `[[ ]]` for conditionals
- Add comments for complex logic

### PowerShell Script (zai.ps1)

- Use approved verbs for function names
- Handle errors gracefully
- Support `-WhatIf` and `-Verbose` where applicable

### General

- Keep scripts portable across platforms
- Don't store secrets in code
- Test before submitting

## Security

- **Never** commit API keys or secrets
- Report security vulnerabilities privately via GitHub Security Advisories
- Ensure file permissions are restrictive for sensitive data

## Code of Conduct

- Be respectful and inclusive
- Focus on constructive feedback
- Help others learn and grow

## Questions?

Open an issue with the `question` label or start a discussion.

Thank you for contributing!
