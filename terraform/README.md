# Firebase Firestore Terraform Configuration

This directory contains Terraform configuration for managing Firebase Firestore security rules for the ReformX iOS app.

## Prerequisites

1. **Google Cloud CLI**: Install and authenticate with gcloud
   ```bash
   # Install gcloud CLI
   curl https://sdk.cloud.google.com | bash
   
   # Authenticate
   gcloud auth login
   gcloud auth application-default login
   ```

2. **Terraform**: Install Terraform (version >= 1.0)
   ```bash
   # macOS
   brew install terraform
   
   # Or download from https://terraform.io/downloads
   ```

3. **Project Access**: Ensure you have the necessary permissions for the `recompx-18fc9` project

## Quick Start

### Option 1: Automated Deployment
```bash
cd terraform
./deploy.sh
```

### Option 2: Manual Deployment
```bash
cd terraform

# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

## Configuration Files

- `main.tf` - Main Terraform configuration
- `variables.tf` - Variable definitions
- `terraform.tfvars` - Variable values
- `firestore.rules` - Firestore security rules
- `deploy.sh` - Automated deployment script

## Firestore Security Rules

The `firestore.rules` file contains security rules that:

1. **Allow users to access their own data**:
   - Users can read/write their own user document
   - Users can read/write their own workouts, meals, and calorie logs
   - Users can read/write their own profile data

2. **Development-friendly**:
   - Includes permissive rules for authenticated users
   - Easy to modify for production use

## Environment Variables

You can override default values by setting environment variables:

```bash
export TF_VAR_project_id="your-project-id"
export TF_VAR_region="us-central1"
export TF_VAR_environment="dev"
```

## Manual Firestore Rules Update

After running Terraform, you still need to manually update the Firestore rules in Firebase Console:

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: `recompx-18fc9`
3. Go to **Firestore Database** → **Rules**
4. Copy the rules from `firestore.rules`
5. Paste them in the rules editor
6. Click **Publish**

## Troubleshooting

### Common Issues

1. **Authentication Error**:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   ```

2. **Permission Denied**:
   - Ensure you have the necessary IAM roles
   - Check if the project ID is correct

3. **API Not Enabled**:
   ```bash
   gcloud services enable firestore.googleapis.com
   ```

### Useful Commands

```bash
# Check current authentication
gcloud auth list

# Check current project
gcloud config get-value project

# List available projects
gcloud projects list

# Enable required APIs
gcloud services enable firestore.googleapis.com
gcloud services enable cloudresourcemanager.googleapis.com
```

## Production Considerations

For production deployment:

1. **Update `terraform.tfvars`**:
   ```hcl
   environment = "prod"
   enable_deletion_protection = true
   ```

2. **Review security rules** in `firestore.rules`
3. **Use proper IAM roles** and service accounts
4. **Enable audit logging**
5. **Set up monitoring and alerting**

## Cleanup

To destroy the resources:
```bash
terraform destroy
```

⚠️ **Warning**: This will delete the Firestore database and all data!
