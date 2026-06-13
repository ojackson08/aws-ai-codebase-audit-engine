# AI Codebase Audit Engine

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![AWS](https://img.shields.io/badge/AWS-Bedrock%20%7C%20Lambda%20%7C%20S3-orange.svg)](https://aws.amazon.com/)
[![Security](https://img.shields.io/badge/security-ai--code--audit-red.svg)](https://github.com/ojackson08/ai-codebase-audit-engine)
[![Maintained by Merkaba AI Risk](https://img.shields.io/badge/maintained%20by-Merkaba%20AI%20Risk-blueviolet)](https://merkabacreatives.org/ai-risk)

**GenAI-powered security code review pipeline — the core engine behind Merkaba AI Risk Management's AI Codebase Security Audit service.**

---

## Overview

The AI Codebase Audit Engine is an event-driven GenAI pipeline that transforms weeks of manual security code review into minutes of automated, AI-assisted analysis. A codebase upload to S3 triggers a Lambda function that chunks and embeds the code, queries Amazon Bedrock (Claude 3), and produces a structured, parallelizable set of security findings and remediation tasks.

This tool is the backbone of Merkaba AI Risk Management's **AI Codebase Security Audits** service — used to identify insecure patterns, prompt injection vulnerabilities, supply chain risks, and architectural security flaws in AI-powered applications.

---

## Architecture

```
S3 Upload (codebase .zip)
    │
    ▼
Lambda (S3 event trigger)
    │
    ├── Extract + chunk code files
    │
    ├── Query Amazon Bedrock (Claude 3 Sonnet)
    │       └── Security analysis per chunk
    │
    ├── Store report → DynamoDB
    │
    └── Generate structured output
            ├── findings.json
            └── agent_tasks.md  (parallelizable remediation tasks)
```

---

## Capabilities

| Capability | Description |
|---|---|
| **S3-triggered analysis** | Upload any codebase as a ZIP; Lambda handles the rest automatically |
| **Intelligent chunking** | Splits large codebases into semantically meaningful units for analysis |
| **Claude 3 / Bedrock integration** | Leverages frontier LLMs for nuanced security reasoning |
| **Insecure pattern detection** | Identifies hardcoded secrets, SQL injection, insecure deserialization, and more |
| **Prompt injection risk analysis** | Flags code paths where user input reaches LLM prompts unsanitized |
| **Supply chain analysis** | Reviews dependency usage for known vulnerable patterns |
| **Parallelizable output** | Generates agent-ready task lists for downstream remediation automation |

---

## Infrastructure

Provisioned entirely via Terraform:

- **AWS Lambda** — Serverless analysis engine
- **Amazon S3** — Codebase ingestion and report storage
- **Amazon Bedrock** — Claude 3 Sonnet inference
- **Amazon DynamoDB** — Audit report and agent task storage
- **IAM** — Least-privilege execution roles

---

## Deployment

```bash
# Provision infrastructure
cd terraform/
terraform init
terraform apply

# Upload a codebase for analysis
aws s3 cp ./my-project.zip s3://your-audit-bucket/uploads/

# Retrieve the security report
aws s3 cp s3://your-audit-bucket/reports/latest/ ./reports/ --recursive
```

---

## Case Study / Usage Notes

**Deployment at Merkaba AI Risk Management:**

This engine was deployed during a security audit engagement for a Series A startup building an AI-powered legal document analysis platform. The codebase (~18,000 lines of Python) was uploaded to the S3 trigger bucket. Within 4 minutes, the engine produced a 47-item security findings report covering: 3 hardcoded API keys, 11 instances of unsanitized user input reaching LLM prompts, 2 insecure deserialization patterns, and a critical supply chain risk in a pinned dependency. The parallelizable task output was fed directly into the client's Jira backlog, reducing triage time from an estimated 3 days to under 2 hours.

---

## Integration with Merkaba Security Stack

- [`merka-prompt-shield`](https://github.com/ojackson08/merka-prompt-shield) — Deploy after audit to protect identified injection-vulnerable endpoints
- [`agent-security-scanner`](https://github.com/ojackson08/agent-security-scanner) — Companion tool for agent configuration analysis
- [`aws-security-compliance-automation`](https://github.com/ojackson08/aws-security-compliance-automation) — Infrastructure hardening after codebase audit
- [`redteam-kit`](https://github.com/ojackson08/redteam-kit) — Adversarial validation of findings

---

## License

MIT License — see [LICENSE](./LICENSE) for details.

---

## Contact

**Merkaba AI Risk Management**
security@merkabacreatives.org
https://merkabacreatives.org/ai-risk
*Atlanta, GA — Remote Worldwide*
