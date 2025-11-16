# ChatGPT Clone - iOS + Supabase

A modern ChatGPT clone built with iOS frontend and Supabase backend, featuring real-time streaming responses, conversation history, and user authentication.

## Project Structure

```
project-ios-chat/
├── iOS/                    # iOS frontend application
│   ├── ChatApp/
│   ├── ChatApp.xcodeproj/
│   └── README.md
├── supabase/               # Supabase backend configuration
│   ├── functions/          # Edge Functions
│   ├── migrations/          # Database migrations
│   ├── config/             # Configuration files
│   └── README.md
├── docs/                    # Project documentation
│   ├── PRODUCT_REQUIREMENTS.md
│   └── TECHNICAL_ARCHITECTURE.md
└── README.md               # This file
```

## Features

- **Real-time Chat**: Stream responses from OpenAI API like ChatGPT
- **Conversation History**: Persistent chat history with conversation management
- **User Authentication**: Secure user login and registration
- **Rate Limiting**: Prevent API abuse with usage tracking
- **Mobile-First**: Native iOS experience with SwiftUI
- **Edge Functions**: Serverless API with Supabase Edge Functions

## Quick Start

1. **Setup Supabase**: Follow instructions in `supabase/README.md`
2. **Setup iOS App**: Follow instructions in `iOS/README.md`
3. **Configure OpenAI**: Add your OpenAI API key to Supabase environment

## Documentation

- [Product Requirements](docs/PRODUCT_REQUIREMENTS.md)
- [Technical Architecture](docs/TECHNICAL_ARCHITECTURE.md)

## Tech Stack

- **Frontend**: SwiftUI, iOS Native
- **Backend**: Supabase (Database, Auth, Edge Functions)
- **AI**: OpenAI GPT API
- **Real-time**: Supabase Real-time subscriptions