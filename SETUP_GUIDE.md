# Setup and Deployment Guide

This guide will walk you through setting up and deploying your ChatGPT clone with iOS frontend and Supabase backend.

## Prerequisites

### Required Accounts
- [ ] Supabase account (free tier works)
- [ ] OpenAI account with API key
- [ ] Apple Developer account (for iOS deployment)
- [ ] Xcode 15.0+ installed

### Development Environment
- [ ] Node.js 18+ installed
- [ ] Supabase CLI installed (`npm install -g supabase`)
- [ ] Swift 5.9+ and iOS 16.0+ support

## Step 1: Supabase Backend Setup

### 1.1 Create Supabase Project
1. Go to [database.new](https://database.new)
2. Create a new project and save your:
   - Project URL
   - Anon Key
   - Service Role Key

### 1.2 Configure Database
```bash
cd supabase
supabase init
supabase link --project-ref your-project-ref
```

### 1.3 Apply Database Migrations
```bash
# Apply the schema and policies
supabase db push
```

### 1.4 Set Environment Variables
In your Supabase dashboard, go to Settings → API and add:
```
OPENAI_API_KEY=sk-your-openai-api-key
RATE_LIMIT_PER_MINUTE=10
RATE_LIMIT_PER_DAY=100
MAX_TOKENS_PER_REQUEST=4000
DEFAULT_MODEL=gpt-3.5-turbo
```

### 1.5 Deploy Edge Functions
```bash
# Deploy all functions
supabase functions deploy chat-completion
supabase functions deploy conversations
supabase functions deploy usage-stats
```

## Step 2: iOS App Setup

### 2.1 Configure Environment
1. Copy the template configuration:
   ```bash
   cp iOS/ChatApp/Config.template.xcconfig iOS/ChatApp/Config.xcconfig
   ```

2. Edit `iOS/ChatApp/Config.xcconfig` with your values:
   ```
   SUPABASE_URL = https://your-project-ref.supabase.co
   SUPABASE_ANON_KEY = your-anon-key-here
   PRODUCT_BUNDLE_IDENTIFIER = com.yourcompany.chatapp
   DEVELOPMENT_TEAM = YOUR_TEAM_ID
   ```

### 2.2 Install Dependencies
The project uses Swift Package Manager. Dependencies are automatically resolved when you open the project in Xcode.

### 2.3 Build and Test
1. Open `iOS/ChatApp.xcodeproj` in Xcode
2. Select your target device/simulator
3. Build and run (⌘+R)

## Step 3: Testing

### 3.1 Test Authentication
1. Create a new user account
2. Verify email confirmation works
3. Test login/logout functionality

### 3.2 Test Chat Functionality
1. Create a new conversation
2. Send messages and verify AI responses
3. Check conversation history persistence
4. Test streaming responses

### 3.3 Test Rate Limiting
1. Send multiple messages quickly
2. Verify rate limiting kicks in after limits
3. Check usage statistics update

## Step 4: Deployment

### 4.1 Backend Deployment
The Supabase backend is automatically deployed when you push functions and migrations.

### 4.2 iOS App Deployment
1. **Archive**: In Xcode, Product → Archive
2. **Validate**: Validate the app archive
3. **Upload**: Upload to App Store Connect
4. **TestFlight**: Distribute to beta testers
5. **App Store**: Submit for review

## Configuration Reference

### Supabase Environment Variables
```
# Required
OPENAI_API_KEY=sk-your-openai-api-key
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-key

# Optional (with defaults)
RATE_LIMIT_PER_MINUTE=10
RATE_LIMIT_PER_DAY=100
MAX_TOKENS_PER_REQUEST=4000
DEFAULT_MODEL=gpt-3.5-turbo
MAX_CONVERSATION_HISTORY=50
```

### iOS Configuration
```
# Required
SUPABASE_URL = https://your-project-ref.supabase.co
SUPABASE_ANON_KEY = your-anon-key-here
PRODUCT_BUNDLE_IDENTIFIER = com.yourcompany.chatapp
DEVELOPMENT_TEAM = YOUR_TEAM_ID

# Optional
OPENAI_API_KEY = your-openai-api-key # For local testing only
```

## Troubleshooting

### Common Issues

#### Database Connection Errors
- Check Supabase project URL and keys
- Verify RLS policies are correctly set
- Check network connectivity

#### Authentication Issues
- Verify email confirmation settings in Supabase
- Check auth policies in database
- Ensure JWT tokens are properly handled

#### OpenAI API Errors
- Verify API key is valid and has credits
- Check rate limits on OpenAI account
- Monitor API usage in OpenAI dashboard

#### iOS Build Errors
- Check Swift version compatibility
- Verify all dependencies are resolved
- Check configuration file values

### Debug Commands
```bash
# Supabase logs
supabase functions logs chat-completion
supabase functions logs conversations

# Database status
supabase status
supabase db diff

# iOS debugging
# Use Xcode console and debugger
```

## Monitoring

### Key Metrics to Monitor
- API response times
- Error rates
- User engagement
- OpenAI token usage
- Rate limit violations

### Logs and Analytics
- Supabase dashboard for function logs
- App Store Connect for app analytics
- OpenAI dashboard for API usage

## Security Considerations

### API Key Management
- Never commit API keys to version control
- Use environment variables for sensitive data
- Rotate keys regularly

### User Data Protection
- All user data is isolated with RLS policies
- Conversations are private to each user
- Usage statistics are user-specific

### Rate Limiting
- Prevents API abuse
- Protects against excessive costs
- Graceful degradation when limits exceeded

## Next Steps

### Enhancement Ideas
- [ ] Voice input support
- [ ] Multiple AI model support
- [ ] Export conversations
- [ ] Search functionality
- [ ] Dark mode
- [ ] Push notifications
- [ ] Offline support

### Scaling Considerations
- Monitor database performance
- Consider connection pooling
- Implement caching strategies
- Plan for increased API costs

## Support

For issues and questions:
1. Check this documentation first
2. Review Supabase documentation
3. Check OpenAI API documentation
4. Search existing GitHub issues
5. Create new issue with detailed information