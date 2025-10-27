# ReformX App Architecture Diagram

## Mermaid Diagram

```mermaid
flowchart LR
  %% ==== TOP ====
  APP[/"ReformX iOS app\nLogin • Home • Meals • Workout"/]
  FIREBASE[(Firebase\nAuth • Firestore\nusers/{uid} • days{YYYY-MM-DD})]
  GATEWAY[[API Gateway\nREST • CORS • Rate limit]]
  FN((Lambda\nMeal Planner • Workout Gen))
  /* remove if not used */ STORE[[(Results Store\n(optional) DynamoDB)]]

  APP --> FIREBASE
  FIREBASE --> GATEWAY
  GATEWAY --> FN
  FN --> STORE

  %% ==== BOTTOM ====
  KB[[Amazon Bedrock (Claude)\nPrompt orchestration]]
  DATA[(USDA Food API / S3\nNutrition & recipes)]

  FIREBASE <--> KB
  KB <--> DATA
  FN <--> FIREBASE

  %% ==== OBSERVABILITY ====
  CW[(CloudWatch\nlogs & metrics)]
  FN --> CW
  GATEWAY --> CW

  classDef box fill:#fff,stroke:#000,stroke-width:1;
  class APP,FIREBASE,GATEWAY,FN,STORE,KB,DATA,CW box;
```

## Architecture Components

### Frontend Layer
- **ReformX iOS App**: SwiftUI-based mobile application with Login, Home, Meals, and Workout features

### Authentication & Data Layer
- **Firebase**: Handles user authentication and stores user profiles and daily tracking data
  - Users collection: `users/{uid}`
  - Daily data: `users/{uid}/days/{YYYY-MM-DD}`

### API Layer
- **API Gateway**: REST API with CORS and rate limiting
- **Lambda Functions**: Serverless compute for meal planning and workout generation

### AI & Data Sources
- **Amazon Bedrock (Claude)**: AI-powered prompt orchestration for personalized recommendations
- **USDA Food API/S3**: Nutrition data and recipe information

### Monitoring
- **CloudWatch**: Logs and metrics for Lambda functions and API Gateway

### Optional Storage
- **DynamoDB**: Results store (currently not implemented but shown as optional)

## Data Flow

1. **User Authentication**: iOS app → Firebase Auth
2. **Data Storage**: User profiles and daily tracking → Firebase Firestore
3. **API Requests**: App → API Gateway → Lambda Functions
4. **AI Processing**: Lambda → Amazon Bedrock → Claude AI
5. **External Data**: Bedrock → USDA Food API for nutrition data
6. **Monitoring**: All components → CloudWatch for observability

## Current Implementation Status

✅ **Implemented:**
- iOS app with all core features
- Firebase authentication and Firestore storage
- API Gateway with Lambda functions
- USDA Food API integration
- CloudWatch monitoring

🔄 **Optional (Not Currently Used):**
- DynamoDB results store
- Direct Firebase ↔ Bedrock connection (currently goes through Lambda)

