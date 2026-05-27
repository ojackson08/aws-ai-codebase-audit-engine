import json
import boto3
import os
import zipfile
import tempfile

s3 = boto3.client('s3')
bedrock = boto3.client('bedrock-runtime')
dynamodb = boto3.resource('dynamodb')

RESULTS_TABLE = os.environ.get('DYNAMODB_TABLE', 'ai-audit-results')

def lambda_handler(event, context):
    """
    AI Codebase Audit Engine
    Triggered when a zip file of a codebase is uploaded to S3.
    Extracts the code, chunks it, sends it to AWS Bedrock (Claude 3 Sonnet),
    and generates an optimization, scalability, and security plan.
    """
    try:
        # Get S3 bucket and key from event
        record = event['Records'][0]
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']
        
        # Download zip to temp storage
        tmp_zip = f"/tmp/{os.path.basename(key)}"
        s3.download_file(bucket, key, tmp_zip)
        
        code_contents = ""
        
        # Extract and read code files
        with zipfile.ZipFile(tmp_zip, 'r') as zip_ref:
            for file_info in zip_ref.infolist():
                if not file_info.is_dir() and not file_info.filename.startswith('.'):
                    # Skip binaries, images, etc. Just simple extension check for demo
                    if file_info.filename.endswith(('.py', '.js', '.ts', '.go', '.java', '.tf', '.json', '.md')):
                        with zip_ref.open(file_info.filename) as f:
                            try:
                                content = f.read().decode('utf-8')
                                code_contents += f"\n--- FILE: {file_info.filename} ---\n{content[:2000]}\n" # truncate for demo
                            except:
                                pass
                                
        if not code_contents:
            return {'statusCode': 400, 'body': 'No readable code found'}

        # Construct prompt for Bedrock
        prompt = f"""
        You are a Senior Principal Engineer and an EV+AI Hybrid Lead.
        Analyze the following codebase and create a comprehensive audit plan.
        Focus on:
        1. Code Optimizations
        2. Scalability Bottlenecks
        3. Performance Improvements
        4. Security Vulnerabilities
        
        For each issue found, create a specific sub-plan that can be assigned to a specialized AI sub-agent for parallel execution.
        
        Codebase:
        {code_contents[:80000]} # Claude 3 Sonnet can handle 200k, but keeping reasonable for demo
        """
        
        # Call Bedrock (Claude 3 Sonnet)
        body = json.dumps({
            "anthropic_version": "bedrock-2023-05-31",
            "max_tokens": 4096,
            "messages": [
                {
                    "role": "user",
                    "content": prompt
                }
            ]
        })
        
        response = bedrock.invoke_model(
            body=body,
            modelId="anthropic.claude-3-sonnet-20240229-v1:0",
            accept="application/json",
            contentType="application/json"
        )
        
        response_body = json.loads(response.get('body').read())
        audit_plan = response_body.get('content')[0].get('text')
        
        # Save results to DynamoDB
        table = dynamodb.Table(RESULTS_TABLE)
        audit_id = key.split('.')[0]
        
        table.put_item(
            Item={
                'AuditId': audit_id,
                'Status': 'COMPLETED',
                'AuditPlan': audit_plan,
                'Timestamp': event['Records'][0]['eventTime']
            }
        )
        
        return {'statusCode': 200, 'body': 'Audit completed successfully'}
        
    except Exception as e:
        print(f"Error in audit engine: {str(e)}")
        return {'statusCode': 500, 'body': str(e)}
