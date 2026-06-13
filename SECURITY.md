# Security Policy

## About This Project

`ai-codebase-audit-engine` is a **security analysis pipeline** developed by Merkaba AI Risk Management. It processes client codebases using Amazon Bedrock (Claude 3) to identify security vulnerabilities. As a tool that handles potentially sensitive source code, its own security posture is critical.

## Supported Versions

| Version | Supported |
|---|---|
| Current main | Yes |

## Reporting a Vulnerability

If you discover a security vulnerability in `ai-codebase-audit-engine` — including issues with how it handles uploaded codebases, IAM permission misconfigurations in the Terraform, or prompt injection vulnerabilities in the analysis prompts — **please do not open a public GitHub issue.**

Report vulnerabilities directly to:

**Email:** security@merkabacreatives.org
**Subject line:** `[SECURITY] ai-codebase-audit-engine — <brief description>`

We will acknowledge receipt within **48 hours** and provide a remediation timeline within **5 business days**.

## Security Design Notes

- All codebase uploads are processed in isolated Lambda execution environments.
- S3 buckets used for ingestion and report storage are private by default with Block Public Access enabled.
- IAM roles follow least-privilege principles — the Lambda execution role has no permissions beyond what is required for its specific task.
- Bedrock API calls are made over AWS PrivateLink where available.
- Audit reports are stored encrypted at rest (SSE-S3).

## Responsible Disclosure

We follow coordinated disclosure. We ask that you give us reasonable time to investigate and patch before public disclosure.

## Contact

Merkaba AI Risk Management
security@merkabacreatives.org
https://merkabacreatives.org/ai-risk
