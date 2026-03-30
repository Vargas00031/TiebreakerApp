# AI Tiebreaker App

An intelligent Flutter app that combines random decision-making with Google Gemini AI to help you make better choices.

## 🎯 Features

### 🤖 AI-Powered Features
- **Smart Suggestions**: Get 5-8 relevant options based on your decision context
- **Personalized Advice**: AI analyzes your options and provides thoughtful guidance
- **Interactive Chat**: Real-time conversation with Gemini for follow-up questions
- **Context-Aware**: AI considers factors like cost, time, enjoyment, and practicality

### 🎲 Traditional Tiebreaker
- **Random Selection**: Animated spinning wheel for fair random choice
- **Option Management**: Add, remove, and organize your choices
- **Visual Feedback**: Winner highlighted with trophy animation
- **Quick Reset**: Clear all options and start fresh

## 🚀 Quick Start

### 1. Setup Gemini API
1. Visit [Google AI Studio](https://aistudio.google.com/app/apikey)
2. Create a free API key
3. Enter the key in the app's setup screen

### 2. Make Your First Decision

#### Example: Choosing Dinner Location
```
Question: "Where should we go for dinner?"
```

**AI Suggests:**
- Italian restaurant downtown
- Sushi bar near the office
- Mexican cantina with live music
- Farm-to-table bistro
- Pizza place with outdoor seating
- Thai restaurant with great reviews
- Steakhouse for special occasion
- Casual burger joint

**Get AI Advice:**
"The Italian restaurant offers a romantic atmosphere but might be pricey. The sushi bar is healthier and closer to your office. Consider your budget and mood - if you want something special, go Italian; if you want convenient and healthy, choose sushi."

**Break the Tie:**
Use the random selector or ask follow-up questions in chat!

## 💡 Use Cases

### 🍽️ Food & Dining
- **Question**: "What should we order for takeout?"
- **AI Suggests**: Pizza, Chinese, Thai, Burgers, Indian, Tacos, Mediterranean, BBQ

### 🎉 Entertainment
- **Question**: "What movie should we watch tonight?"
- **AI Suggests**: Action thriller, Romantic comedy, Sci-fi epic, Documentary, Horror film, Classic drama, Indie flick, Family movie

### 🏃‍♂️ Activities
- **Question**: "What should we do this weekend?"
- **AI Suggests**: Hiking local trails, Visiting museum, Beach day, Cooking class, Game night, City exploration, Sports event, Relaxing at home

### 💼 Work Decisions
- **Question**: "Which project should we prioritize?"
- **AI Suggests**: Client deadline, Internal tool, Marketing campaign, Research & development, Team training, Infrastructure upgrade, Customer feedback analysis, Budget planning

## 🎮 How to Use

### Step 1: Enter Your Decision
Type your question in the "What decision are you trying to make?" field.

### Step 2: Get AI Suggestions
Click "Get AI Suggestions" to receive 5-8 relevant options automatically.

### Step 3: Customize Options
- Add your own options manually
- Remove AI suggestions you don't like
- Mix AI and manual options

### Step 4: Get Advice (Optional)
Click "Get Advice" to receive personalized guidance on your options.

### Step 5: Make the Choice
- Use "Break the Tie!" for random selection
- Or chat with AI for more help

### Step 6: Chat Follow-up
Click the chat icon to ask:
- "Which option is most budget-friendly?"
- "What's the best choice for a rainy day?"
- "Can you help me decide between option A and B?"

## 🛠️ Technical Features

### Architecture
- **Flutter**: Cross-platform mobile app
- **Google Generative AI**: Gemini 1.5 Flash model
- **Material Design 3**: Modern, intuitive UI
- **State Management**: StatefulWidget with animation controllers

### Key Components
- `GeminiService`: Handles all AI interactions
- `TiebreakerHomePage`: Main app interface
- Animated transitions and loading states
- Responsive design for all screen sizes

## 🔧 Installation

### Prerequisites
- Flutter SDK (>= 3.10.4)
- Dart SDK
- Google Gemini API key

### Setup
```bash
# Clone the repository
git clone <repository-url>
cd tiebreaker_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 📱 Screenshots & Examples

### Example 1: Restaurant Decision
```
Question: "Where should we go for our anniversary dinner?"
AI Suggestions: 
- Fine dining steakhouse
- Italian restaurant with wine selection
- Seafood restaurant with ocean view
- French bistro with romantic ambiance
- Rooftop bar with city lights
Winner: Italian restaurant with wine selection 🏆
```

### Example 2: Weekend Activity
```
Question: "What outdoor activity should we do?"
AI Suggestions:
- Mountain biking trail
- Beach volleyball
- Kayaking on the lake
- Rock climbing gym
- Photography walk in the park
- Farmers market visit
- Outdoor yoga session
- Mini golf adventure
AI Advice: "Consider your fitness level and weather. Kayaking offers great exercise but requires good weather. Photography walk is relaxing and accessible to all fitness levels."
```

## 🎯 Why AI + Random?

The combination works perfectly because:
- **AI** provides intelligent, context-aware options
- **Random** removes analysis paralysis
- **Chat** offers personalized guidance
- **Together** they make decision-making both smart and fun

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is open source and available under the MIT License.
