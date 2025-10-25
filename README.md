# Namer App

## Getting Started

An app that generate wordpair in English with sleek animation and has Favorite page to maintain your favorite wordpair

The app is responsive, it fits every gadget (mobile/tablet/desktop)

### 🎯 A Complete App Flow:

1. 🚀 START: main() → runApp(MyApp())
    - Flutter App start here
2. 🏗️ SETUP: MyApp (StatelessWidget)
    - Set MyAppState to all app via ChangeNotifierProvider
    - Set global theme (Material3, colorScheme greenAccent)
    - Set MyHomePage as home screen
3. 📊 STATE MANAGEMENT: MyAppState (ChangeNotifier)
    - Maintain data: current WordPair & favorites list
    - Method: getNext() → change word, toggleFavorite() → toggle favorites
    - notifyListeners() → trigger UI update to watched widget
4. 🏠 HOME SCREEN: MyHomePage (StatefulWidget)
    - Maintain state navigation (selectedIndex)
    - LayoutBuilder → responsive design according to screen size
    - NavigationRail → sidebar navigation
    - SetState() → update selectedIndex & trigger rebuild
5. 🔄 NAVIGATION FLOW:
    User tap menu → onDestinationSelected → setState() → rebuild →
    switch(selectedIndex) → show appropriate page
6. 📄 PAGES:
    - GeneratorPage (index 0): Shows random words + favorit functionality
    - Placeholder (index 1): Favorites page
7. 🎴 GENERATOR PAGE:
    - Watch MyAppState → auto-update when state change
    - Show BigCard with current WordPair
    - Like button: toggleFavorite() → update icon & favorites list
    - Next button: getNext() → change to new random word
8. 🃏 BIG CARD WIDGET:
    - Stateless widget to show WordPair with styling
    - Use Theme data for visual consistency
    - Card with primary color, text with onPrimary color
9. 💫 REACTIVE UPDATES:
    - context.watch() → subscribe to state changes
    - notifyListeners() → notify all subscribers
    - setState() → rebuild stateful widget
    - Hot reload → developer can see changes instantly
10. 🎨 UI/UX:
     - Responsive: NavigationRail extended/compact based on screen width
     - Theming: Consistent colors & typography using ThemeData
     - Accessibility: semanticsLabel for screen readers
     - Visual Feedback: Change favorite icon based on state
🔁 CYCLE: User interacted → State changed → UI updated → Repeat...
USER ACTION → STATE CHANGE → UI UPDATE
     ↓           ↓           ↓
 Tap "Next" → getNext() → BigCard update
 Tap "Like" → toggleFavorite() → Icon update + Favorites list
 Tap Menu → setState() → Page switch

### How to run
```bash
git clone https://www.github.com/AndikaPrasetia/namer-app.git
cd namer_app
```

```bash
flutter pub get
flutter run
```

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
