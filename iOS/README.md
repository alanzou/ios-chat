# iOS ChatGPT Clone

Native iOS application for the ChatGPT clone built with SwiftUI.

## Prerequisites

- Xcode 15.0+
- iOS 16.0+
- Swift 5.9+
- An Apple Developer account (for device testing)

## Setup

1. **Clone the repository**
2. **Open the project**: Open `ChatApp.xcodeproj` in Xcode
3. **Configure environment**: 
   - Copy `Config.template.xcconfig` to `Config.xcconfig`
   - Add your Supabase project URL and anon key
4. **Build and run**: Select your target device/simulator and run

## Project Structure

```
iOS/
├── ChatApp/
│   ├── Models/           # Data models
│   ├── Views/            # SwiftUI views
│   ├── ViewModels/       # Business logic
│   ├── Services/         # API and data services
│   ├── Utils/            # Helper utilities
│   └── Resources/        # Assets and configuration
├── ChatApp.xcodeproj/    # Xcode project
└── README.md            # This file
```

## Key Components

### Models
- `Conversation`: Chat session data
- `Message`: Individual message data
- `User`: User profile information

### Views
- `ChatView`: Main chat interface
- `ConversationListView`: List of conversations
- `AuthView`: Login/register screens
- `MessageBubble`: Individual message display

### Services
- `SupabaseService`: Handles Supabase API calls
- `OpenAIService`: Manages OpenAI integration
- `AuthService`: Authentication logic

## Configuration

Create a `Config.xcconfig` file with:
```
SUPABASE_URL = your_supabase_project_url
SUPABASE_ANON_KEY = your_supabase_anon_key
```

## Development

### Adding New Features
1. Follow MVVM architecture pattern
2. Create appropriate models, views, and viewmodels
3. Add unit tests for business logic
4. Update documentation

### Testing
- Unit tests for ViewModels and Services
- UI tests for critical user flows
- Test on multiple device sizes and iOS versions

## Deployment

1. **Archive**: Product → Archive in Xcode
2. **Validate**: Validate the app archive
3. **Upload**: Upload to App Store Connect
4. **TestFlight**: Distribute to beta testers
5. **App Store**: Submit for review

## Troubleshooting

### Common Issues
- **Build Errors**: Check Swift version and dependencies
- **Network Issues**: Verify Supabase configuration
- **Authentication**: Check auth policies in Supabase

### Debug Tips
- Use Xcode console for detailed error messages
- Check network requests in Xcode's network debugger
- Monitor Supabase logs for backend issues