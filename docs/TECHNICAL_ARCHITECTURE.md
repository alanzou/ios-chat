# Technical Architecture - ChatGPT Clone

## System Architecture

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│   iOS Client    │────▶│  Supabase Auth   │────▶│  OpenAI API     │
│   (SwiftUI)     │     │  Edge Functions  │     │                 │
└─────────────────┘     └──────────────────┘     └─────────────────┘
         │                       │                        │
         ▼                       ▼                        ▼
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  Local Storage  │     │  Supabase DB     │     │  Real-time      │
│  (User Data)    │     │  (Messages,      │     │  Subscriptions  │
│                 │     │  Conversations)  │     │                 │
└─────────────────┘     └──────────────────┘     └─────────────────┘
```

## Technology Stack

### Frontend (iOS)
- **Language**: Swift 5.9+
- **Framework**: SwiftUI 3.0+
- **Architecture**: MVVM (Model-View-ViewModel)
- **Networking**: URLSession with async/await
- **Local Storage**: UserDefaults for user preferences
- **Real-time**: WebSocket connections via Supabase

### Backend (Supabase)
- **Database**: PostgreSQL 15+
- **Authentication**: Supabase Auth (JWT-based)
- **Edge Functions**: Deno Runtime
- **Real-time**: PostgreSQL logical replication
- **Storage**: Supabase Storage for file uploads

### AI Integration
- **API**: OpenAI GPT-4/GPT-3.5 Turbo
- **Streaming**: Server-sent events (SSE)
- **Rate Limiting**: Token bucket algorithm
- **Context Management**: Sliding window approach

## Database Schema

### Tables

#### `conversations`
```sql
CREATE TABLE conversations (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### `messages`
```sql
CREATE TABLE messages (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### `usage_stats`
```sql
CREATE TABLE usage_stats (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  tokens_used INTEGER NOT NULL,
  model TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Indexes
```sql
CREATE INDEX idx_conversations_user_id ON conversations(user_id);
CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX idx_usage_stats_user_id ON usage_stats(user_id);
```

### Row Level Security (RLS)
```sql
-- Enable RLS
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE usage_stats ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can view own conversations" ON conversations
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create own conversations" ON conversations
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view messages from own conversations" ON messages
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM conversations
      WHERE conversations.id = messages.conversation_id
      AND conversations.user_id = auth.uid()
    )
  );
```

## API Design

### Edge Functions

#### `chat-completion`
**Endpoint**: `POST /functions/v1/chat-completion`
**Purpose**: Handle chat completion requests with streaming

Request:
```json
{
  "conversation_id": "uuid",
  "message": "Hello, how are you?",
  "model": "gpt-4"
}
```

Response (Streaming):
```
data: {"content": "I'm doing well, thank you!"}
data: {"content": " How can I help you today?"}
data: {"done": true}
```

#### `conversations`
**Endpoints**:
- `GET /functions/v1/conversations` - List user conversations
- `POST /functions/v1/conversations` - Create new conversation
- `DELETE /functions/v1/conversations/:id` - Delete conversation

## iOS Architecture

### MVVM Pattern
```
View (SwiftUI) ←→ ViewModel ←→ Model (Supabase)
     │                    │              │
     ▼                    ▼              ▼
User Interface     Business Logic    Data Layer
```

### Key Components

#### Models
- `Conversation`: Chat session data
- `Message`: Individual message data
- `User`: User profile and authentication
- `UsageStats`: API usage tracking

#### ViewModels
- `ChatViewModel`: Handles chat logic and state
- `AuthViewModel`: Manages authentication
- `ConversationListViewModel`: Manages conversation list

#### Services
- `SupabaseService`: Handles all Supabase interactions
- `OpenAIService`: Manages OpenAI API calls
- `StorageService`: Local data persistence

### Data Flow

1. **User Authentication**: Supabase Auth manages JWT tokens
2. **Message Sending**: iOS app → Edge Function → OpenAI API
3. **Response Streaming**: OpenAI API → Edge Function → iOS app
4. **Data Persistence**: All data stored in PostgreSQL with RLS

## Security Considerations

### Authentication
- JWT tokens with automatic refresh
- Row Level Security on all database tables
- API key protection (server-side only)

### Rate Limiting
- Token bucket algorithm per user
- Daily and monthly usage limits
- Graceful degradation for exceeded limits

### Data Protection
- All data encrypted in transit (HTTPS)
- Database encryption at rest
- User data isolation with RLS policies

## Performance Optimization

### Database
- Proper indexing on foreign keys
- Query optimization with EXPLAIN plans
- Connection pooling with Supabase

### API
- Edge Functions for low latency
- Caching strategies for frequently accessed data
- Request batching where appropriate

### iOS App
- Lazy loading of conversation history
- Image caching and optimization
- Background data synchronization

## Monitoring and Logging

### Metrics
- API response times
- Error rates and types
- User engagement metrics
- OpenAI token usage

### Logging
- Structured logging with correlation IDs
- Error tracking with context
- Performance monitoring
- User activity audit logs

## Deployment

### iOS App
- App Store deployment with TestFlight testing
- Over-the-air updates with App Store Connect
- Crash reporting with Xcode Organizer

### Supabase
- Database migrations with version control
- Edge Functions deployment via CLI
- Environment-specific configurations
- Backup and disaster recovery plans