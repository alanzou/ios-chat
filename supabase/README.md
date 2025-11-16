# Supabase Backend

Supabase backend configuration for the ChatGPT clone, including database schema, edge functions, and authentication setup.

## Prerequisites

- Supabase account (free tier works)
- Node.js 18+ (for local development)
- Supabase CLI installed
- OpenAI API key

## Setup

1. **Install Supabase CLI**
   ```bash
   npm install -g supabase
   ```

2. **Initialize Supabase Project**
   ```bash
   supabase init
   ```

3. **Link to your Supabase project**
   ```bash
   supabase link --project-ref your-project-ref
   ```

4. **Set up environment variables**
   ```bash
   # In your Supabase dashboard
   OPENAI_API_KEY=your_openai_api_key
   RATE_LIMIT_PER_MINUTE=10
   RATE_LIMIT_PER_DAY=100
   ```

## Project Structure

```
supabase/
├── functions/           # Edge Functions
│   ├── chat-completion/ # Main chat function
│   ├── conversations/   # Conversation management
│   └── usage-stats/     # Usage tracking
├── migrations/          # Database migrations
│   ├── 20231116000000_initial_schema.sql
│   └── 20231116000001_add_policies.sql
├── config/              # Configuration files
│   └── seed.sql         # Sample data
└── README.md           # This file
```

## Database Setup

### Run Migrations
```bash
supabase db push
```

### Local Development
```bash
supabase start  # Start local Supabase
supabase stop   # Stop local Supabase
```

## Edge Functions

### Chat Completion Function
- **File**: `functions/chat-completion/index.ts`
- **Purpose**: Handle OpenAI API calls with streaming
- **Endpoint**: `/functions/v1/chat-completion`

### Conversation Management
- **File**: `functions/conversations/index.ts`
- **Purpose**: CRUD operations for conversations
- **Endpoints**: 
  - `GET /functions/v1/conversations`
  - `POST /functions/v1/conversations`
  - `DELETE /functions/v1/conversations/:id`

### Usage Statistics
- **File**: `functions/usage-stats/index.ts`
- **Purpose**: Track API usage and enforce limits
- **Endpoint**: `/functions/v1/usage-stats`

## Environment Variables

Add these to your Supabase project settings:

```env
# OpenAI Configuration
OPENAI_API_KEY=sk-your-openai-api-key
OPENAI_ORGANIZATION_ID=your-org-id
OPENAI_PROJECT_ID=your-project-id

# Rate Limiting
RATE_LIMIT_PER_MINUTE=10
RATE_LIMIT_PER_DAY=100
MAX_TOKENS_PER_REQUEST=4000

# Model Configuration
DEFAULT_MODEL=gpt-4
MAX_CONVERSATION_HISTORY=50
```

## Security

### Row Level Security (RLS)
All tables have RLS enabled with appropriate policies:
- Users can only access their own data
- Service role can manage usage statistics
- Anonymous users cannot access any data

### API Security
- JWT-based authentication
- Rate limiting per user
- Input validation and sanitization
- CORS configuration for iOS app

## Development

### Local Testing
```bash
supabase functions serve --env-file .env.local
```

### Deploy Functions
```bash
supabase functions deploy chat-completion
supabase functions deploy conversations
supabase functions deploy usage-stats
```

### Database Migrations
```bash
# Create new migration
supabase migration new migration_name

# Apply migrations
supabase db push

# Generate types
supabase gen types typescript --local > types.ts
```

## Monitoring

### Logs
- Check function logs in Supabase dashboard
- Use `supabase functions logs` CLI command
- Monitor database performance in dashboard

### Metrics
- API response times
- Error rates
- User engagement
- OpenAI token usage

## Troubleshooting

### Common Issues
- **Function Deployment**: Check function syntax and dependencies
- **Database Connection**: Verify connection strings and permissions
- **Rate Limiting**: Monitor usage and adjust limits as needed
- **OpenAI API**: Check API key validity and quota

### Debug Commands
```bash
supabase status          # Check local status
supabase functions logs  # View function logs
supabase db diff         # Check schema differences
```

## Production Deployment

1. **Test thoroughly** in local environment
2. **Deploy to staging** first
3. **Monitor metrics** after deployment
4. **Set up alerts** for errors and performance
5. **Regular backups** of database