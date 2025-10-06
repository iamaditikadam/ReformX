#!/bin/bash

# Deployment script for Firebase Firestore security rules using Terraform

set -e

echo "🚀 Deploying Firebase Firestore security rules with Terraform..."

# Check if gcloud is installed and authenticated
if ! command -v gcloud &> /dev/null; then
    echo "❌ gcloud CLI is not installed. Please install it first."
    exit 1
fi

# Check if user is authenticated
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
    echo "❌ Not authenticated with gcloud. Please run 'gcloud auth login' first."
    exit 1
fi

# Set the project
PROJECT_ID="recompx-18fc9"
echo "📋 Setting project to: $PROJECT_ID"
gcloud config set project $PROJECT_ID

# Enable required APIs
echo "🔧 Enabling required Google Cloud APIs..."
gcloud services enable firestore.googleapis.com
gcloud services enable cloudresourcemanager.googleapis.com

# Initialize Terraform
echo "🏗️  Initializing Terraform..."
terraform init

# Plan the deployment
echo "📋 Planning Terraform deployment..."
terraform plan

# Ask for confirmation
read -p "Do you want to apply these changes? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Applying Terraform configuration..."
    terraform apply -auto-approve
    
    echo "✅ Deployment completed successfully!"
    echo "📋 Firestore database: $(terraform output -raw firestore_database_name)"
    echo "🆔 Database ID: $(terraform output -raw firestore_database_id)"
    
    echo ""
    echo "🔐 Next steps:"
    echo "1. Update your Firestore security rules in Firebase Console"
    echo "2. Copy the rules from terraform/firestore.rules"
    echo "3. Paste them in Firebase Console > Firestore Database > Rules"
    echo "4. Click 'Publish'"
    
else
    echo "❌ Deployment cancelled."
    exit 1
fi
