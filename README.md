# AI Codebase Audit Engine (EV+AI Hybrid Workflow)

## The Problem
Conducting comprehensive code reviews for optimization, scalability, performance, and security across an entire legacy codebase takes human engineering teams weeks or months. 

## The Solution
This project embodies the **"EV+AI Hybrid Hire"** philosophy. It is an event-driven AWS architecture that automatically ingests a codebase, analyzes it using Amazon Bedrock (Claude 3 Sonnet), and outputs a structured execution plan. 

Crucially, the output isn't just a list of bugs—it generates specific sub-plans designed to be assigned to specialized AI sub-agents for parallel execution.

## Architecture
1. **Amazon S3:** Developer uploads a `.zip` of the codebase to the ingest bucket.
2. **S3 Event Notifications:** Automatically triggers the Audit Engine Lambda.
3. **AWS Lambda (Python):** Downloads the zip, extracts the code, chunks it, and constructs a specialized prompt.
4. **Amazon Bedrock:** Invokes Anthropic's Claude 3 Sonnet model to analyze the code and generate the parallel execution sub-plans.
5. **Amazon DynamoDB:** Stores the final audit report and agent execution plans.
6. **Terraform:** Provisions the entire stack.

## Business Impact
- **Orchestrating AI at Scale:** Transforms a single Senior Engineer into an orchestrator of a 50+ AI agent team.
- **Massive Time Reduction:** Reduces the time required to map and plan a full codebase refactor from weeks to minutes.
- **Actionable Output:** Outputs parallelizable tasks ready for immediate execution by autonomous coding agents.
