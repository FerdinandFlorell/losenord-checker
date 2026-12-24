# VISION.md

## Long-Term Vision

To make it easy and safe for anyone to check whether a password has been exposed in known data breaches before using it, without giving up password privacy.

## Target State (Goal)

Password Checker should be a simple, trustworthy command-line tool that gives users a clear and quick answer about password exposure. It should combine local wordlist checks with the Have I Been Pwned (HIBP) k-anonymity API in a way that keeps the full password on the user's machine.

## Problem Area

Password reuse and leaked credentials are common causes of account compromise. Many users do not know whether a password has already appeared in breaches, and manually checking is inconvenient. At the same time, password checks must be handled carefully so the password itself is never exposed or sent to third-party services.

## Future Development / Direction

- Add command-line options (for example, custom wordlist path, quiet/verbose output, and non-interactive input modes for controlled use cases).
- Improve usability and error handling (clearer messages, exit codes, and dependency checks).
- Support additional local wordlists and configurable trusted data sources.
- Improve portability and installation (packaging, versioning, and release documentation).
- Add automated tests and quality checks while keeping the tool small, transparent, and privacy-focused.

## Disclaimer

This document was written with the assistance of an AI agent.
