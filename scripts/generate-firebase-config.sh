#!/bin/bash

# Generate Firebase configuration from .env file
# This script creates GoogleService-Info.plist from environment variables

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🔧 Generating Firebase configuration from .env file...${NC}"

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo -e "${RED}❌ Error: .env file not found${NC}"
    echo "Please create a .env file with your Firebase configuration"
    exit 1
fi

# Check if template exists
if [ ! -f "GoogleService-Info.plist.template" ]; then
    echo -e "${RED}❌ Error: GoogleService-Info.plist.template not found${NC}"
    exit 1
fi

# Function to get value from .env file
get_env_value() {
    local key=$1
    grep "^${key}=" .env | cut -d '=' -f2- | tr -d '\r'
}

# Get Firebase configuration values
FIREBASE_API_KEY=$(get_env_value "FIREBASE_API_KEY")
FIREBASE_GCM_SENDER_ID=$(get_env_value "FIREBASE_GCM_SENDER_ID")
FIREBASE_PROJECT_ID=$(get_env_value "FIREBASE_PROJECT_ID")
FIREBASE_STORAGE_BUCKET=$(get_env_value "FIREBASE_STORAGE_BUCKET")
FIREBASE_GOOGLE_APP_ID=$(get_env_value "FIREBASE_GOOGLE_APP_ID")
FIREBASE_BUNDLE_ID=$(get_env_value "FIREBASE_BUNDLE_ID")

# Validate that all required values are present
required_vars=("FIREBASE_API_KEY" "FIREBASE_GCM_SENDER_ID" "FIREBASE_PROJECT_ID" "FIREBASE_STORAGE_BUCKET" "FIREBASE_GOOGLE_APP_ID" "FIREBASE_BUNDLE_ID")

for var in "${required_vars[@]}"; do
    if [ -z "${!var}" ]; then
        echo -e "${RED}❌ Error: Missing required environment variable: ${var}${NC}"
        exit 1
    fi
done

# Generate GoogleService-Info.plist from template
echo -e "${YELLOW}📝 Creating GoogleService-Info.plist...${NC}"

# Use sed to replace placeholders with actual values
sed -e "s/YOUR_FIREBASE_API_KEY_HERE/${FIREBASE_API_KEY}/g" \
    -e "s/YOUR_FIREBASE_GCM_SENDER_ID_HERE/${FIREBASE_GCM_SENDER_ID}/g" \
    -e "s/YOUR_FIREBASE_PROJECT_ID_HERE/${FIREBASE_PROJECT_ID}/g" \
    -e "s/YOUR_FIREBASE_STORAGE_BUCKET_HERE/${FIREBASE_STORAGE_BUCKET}/g" \
    -e "s/YOUR_FIREBASE_GOOGLE_APP_ID_HERE/${FIREBASE_GOOGLE_APP_ID}/g" \
    -e "s/YOUR_FIREBASE_BUNDLE_ID_HERE/${FIREBASE_BUNDLE_ID}/g" \
    GoogleService-Info.plist.template > GoogleService-Info.plist

echo -e "${GREEN}✅ GoogleService-Info.plist generated successfully!${NC}"
echo -e "${YELLOW}📋 Configuration Summary:${NC}"
echo "   - Project ID: ${FIREBASE_PROJECT_ID}"
echo "   - Bundle ID: ${FIREBASE_BUNDLE_ID}"
echo "   - Storage Bucket: ${FIREBASE_STORAGE_BUCKET}"
echo "   - API Key: ${FIREBASE_API_KEY:0:10}...${FIREBASE_API_KEY: -10}"
echo "   - GCM Sender ID: ${FIREBASE_GCM_SENDER_ID}"
echo "   - Google App ID: ${FIREBASE_GOOGLE_APP_ID:0:20}..."

echo -e "${GREEN}🔒 Security Note: GoogleService-Info.plist contains sensitive data and should not be committed to version control${NC}"
