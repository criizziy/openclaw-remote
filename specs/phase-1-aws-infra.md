# Phase 1: AWS Infrastructure

## Goal

Add a personal AWS CLI profile (without touching work profiles) and provision a Lightsail instance.

## Prerequisites

- AWS account created (root user, email + password)
- AWS CLI v2 installed locally (confirmed: v2.27.53)

## Step 1.1: Create IAM User (Manual — AWS Console)

1. Log into https://console.aws.amazon.com with your root email
2. Go to **IAM** → **Users** → **Create user**
3. Username: `openclaw-admin`
4. Attach policy: `AdministratorAccess`
5. Go to **Security credentials** → **Create access key** → choose "Command Line Interface (CLI)"
6. Save the **Access Key ID** and **Secret Access Key**

## Step 1.2: Add Personal AWS Profile

Append to `~/.aws/config` (existing work profiles are NOT modified):

```ini
[profile personal]
region = us-east-1
output = json
```

Append to `~/.aws/credentials`:

```ini
[personal]
aws_access_key_id = <ACCESS_KEY_ID>
aws_secret_access_key = <SECRET_ACCESS_KEY>
```

### Test Route

```bash
aws sts get-caller-identity --profile personal
```

Expected output:
```json
{
  "UserId": "AIDA...",
  "Account": "<your-account-id>",
  "Arn": "arn:aws:iam::<account-id>:user/openclaw-admin"
}
```

## Step 1.3: Create Lightsail Instance

```bash
aws lightsail create-instances \
  --profile personal \
  --region us-east-1 \
  --instance-names openclaw-bogota \
  --availability-zone us-east-1a \
  --blueprint-id ubuntu_24_04 \
  --bundle-id small_3_0 \
  --tags key=project,value=openclaw
```

### Test Route

```bash
aws lightsail get-instance --profile personal --instance-name openclaw-bogota \
  --query 'instance.state.name' --output text
```

Expected: `running`

## Step 1.4: Static IP + SSH Key

```bash
# Allocate and attach static IP
aws lightsail allocate-static-ip --profile personal --static-ip-name openclaw-ip
aws lightsail attach-static-ip --profile personal \
  --static-ip-name openclaw-ip \
  --instance-name openclaw-bogota

# Download SSH key
aws lightsail download-default-key-pair --profile personal \
  --query 'privateKeyBase64' --output text | base64 -d > ~/.ssh/lightsail-openclaw.pem
chmod 600 ~/.ssh/lightsail-openclaw.pem

# Get the IP
aws lightsail get-static-ip --profile personal --static-ip-name openclaw-ip \
  --query 'staticIp.ipAddress' --output text
```

Add to `~/.ssh/config`:

```
Host openclaw
  HostName <STATIC_IP>
  User ubuntu
  IdentityFile ~/.ssh/lightsail-openclaw.pem
```

### Test Route

```bash
ssh openclaw "echo 'SSH connection successful'"
```

Expected: `SSH connection successful`

## Cleanup (if needed)

```bash
aws lightsail delete-instance --profile personal --instance-name openclaw-bogota
aws lightsail release-static-ip --profile personal --static-ip-name openclaw-ip
```
