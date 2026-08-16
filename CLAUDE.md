# iOS Dictation Keyboard - Project Documentation

## Project Overview

This is a custom iOS keyboard extension focused on dictation/voice input with real-time speech-to-text and word-by-word deletion capability. The keyboard has a minimalist UI with no traditional letter keys - only a large microphone button and a delete word button.

## Architecture

### Two Targets

1. **DictationKeyboard** (Main App)
   - Container app required by iOS for keyboard extensions
   - Minimal UI with instructions to enable keyboard in Settings
   - Files: `AppDelegate.swift`, `SceneDelegate.swift`, `ViewController.swift`

2. **DictationKeyboardExtension** (Keyboard Extension)
   - Actual custom keyboard implementation
   - Requires "Full Access" to work with speech recognition

### Core Components

#### DictationManager.swift
- Handles speech recognition using `SFSpeechRecognizer`
- Manages audio input via `AVAudioEngine`
- Delegates:
  - `dictationDidUpdateTranscription()` - Live text updates
  - `dictationDidFinish()` - Recording stopped
  - `dictationDidFail()` - Error handling
  - `dictationDidChangeRecordingState()` - UI state updates
- Key methods:
  - `startDictation()` - Begin recording
  - `stopDictation()` - End recording and send text
  - `deleteLastWord()` - Remove last word from transcription

#### WordUtils.swift
- `deleteLastWord(from:)` - Splits by space, removes last word, rejoins
- `getWords(from:)` - Returns array of words

#### KeyboardViewController.swift
- Extends `UIInputViewController` (iOS keyboard extension requirement)
- Manages keyboard lifecycle and layout
- Coordinates DictationManager with UI
- Inserts text via `textDocumentProxy.insertText()`

#### UI Components (Sources/UI/)

**MicrophoneButton.swift**
- Custom UIButton subclass (120x120)
- Blue background with white mic icon
- Animated pulse overlay shows recording state
- Haptic feedback on press
- Scale animation on tap

**TranscriptionDisplay.swift**
- UITextView showing real-time transcription
- Auto-scrolls to show latest text
- Displays placeholder text when idle

**KeyboardView.swift**
- Main UIView organizing all keyboard elements
- Vertical layout:
  1. TranscriptionDisplay (top, 120pt)
  2. MicrophoneButton (center, 120x120)
  3. Delete Word button (below, 150x44)

## Key Implementation Details

### Speech Recognition Authorization
- Requests `NSSpeechRecognitionUsageDescription` on first use
- Checks `SFSpeechRecognizer.authorizationStatus()` before recording
- Handles permission denials gracefully

### Audio Session
- Category: `.playAndRecord` with `.duckOthers` option
- Reduces host app audio volume during dictation
- Must handle audio interruptions

### Word Deletion Strategy
```swift
let words = text.split(separator: " ", omittingEmptySubsequences: true)
let withoutLast = words.dropLast().joined(separator: " ")
```
- Adds trailing space after deletion for fluent typing
- Handles empty input gracefully

### Text Insertion
- Uses `textDocumentProxy.insertText()` to send text to host app
- Called when user taps mic to stop recording
- No undo capability (iOS keyboard limitation)

## File Structure

```
DictationKeyboardExtension/Sources/
├── DictationManager.swift       [200 lines] Speech recognition + audio
├── WordUtils.swift              [15 lines]  Word manipulation
├── KeyboardViewController.swift  [55 lines]  Extension controller
└── UI/
    ├── KeyboardView.swift       [65 lines]  Main layout
    ├── MicrophoneButton.swift   [85 lines]  Animated mic button
    └── TranscriptionDisplay.swift [45 lines] Text display

DictationKeyboard/Sources/
├── AppDelegate.swift            [15 lines]  App setup
├── SceneDelegate.swift          [25 lines]  Scene setup
└── ViewController.swift          [40 lines]  App UI
```

## Configuration Files

### Keyboard Extension

**Info.plist**
- Bundle type: XPC (com.apple.inputmethod)
- Min iOS: 14.2
- Extension point: com.apple.inputmethod
- Principal class: KeyboardViewController
- RequestsOpenAccess: true (enables speech recognition)
- Speech recognition + microphone usage descriptions required

**Entitlements**
- com.apple.security.application-groups (for potential inter-app communication)

### Main App

**Info.plist**
- Bundle type: APPL
- Scene configuration for UIKit-based app
- Main storyboard (not used, initialized via SceneDelegate)

## Testing Approach

### Manual Test Cases
1. **Start Recording**: Tap mic → visual feedback (blue bg, pulse animation)
2. **Transcription Updates**: Speak → text appears in real-time
3. **Stop Recording**: Tap mic again → text inserts into host app
4. **Word Deletion**: Delete button removes last word
5. **Multiple Deletions**: Rapid delete taps work correctly
6. **Permission Handling**: First launch prompts for permissions
7. **App Compatibility**: Works in Notes, Messages, Mail, Safari

### Known Limitations
- Speech recognition requires internet connection
- May not work reliably on simulators
- Full Access toggle required on iOS 14.3+
- No undo capability (iOS limitation)

## Future Enhancements

Priority:
1. Settings screen for language selection
2. Recording timer display
3. Copy/paste for transcribed text
4. Undo/redo functionality

Nice-to-have:
1. Confidence score display
2. Custom keyboard appearance
3. Punctuation prediction
4. Multiple language support
5. Recording history

## Common Issues & Solutions

### Issue: "Requires Full Access"
**Solution**: iOS requires full access for keyboard extensions to use speech recognition. Users must enable this in Settings > General > Keyboard > Keyboards.

### Issue: Text not inserting
**Solution**: Verify host app supports text input and keyboard has full access enabled.

### Issue: Speech recognition unavailable
**Solution**: Check internet connection, try on real device (simulators limited), verify speech recognition permission granted.

### Issue: Keyboard not appearing
**Solution**: Enable in Settings > General > Keyboard > Keyboards, restart device if needed.

## Development Notes

- Keyboard extensions run in a sandbox with limited resource access
- Must use UIInputViewController for keyboard integration
- Audio session management is critical to avoid conflicts
- UI must be responsive - avoid heavy processing on main thread
- Test on real device for accurate speech recognition behavior

## Dependencies

- Foundation (standard library)
- UIKit (UI framework)
- Speech (speech recognition)
- AVFoundation (audio capture)
- All are system frameworks, no third-party dependencies

## Swift Version

- Minimum: Swift 5.5
- Deployment Target: iOS 14.2+
