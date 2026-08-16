# iOS Dictation Keyboard

A custom iOS keyboard extension focused on voice input with real-time transcription and word-by-word deletion capability.

## Features

- **Dictation-Only Interface**: Minimalist UI centered on voice input
- **Large Microphone Button**: Easy-to-tap, animated mic button for recording
- **Real-Time Transcription**: See text appear as you speak
- **Delete Word Button**: Quick correction by removing the last word
- **Visual Feedback**: Recording state indicators with haptic feedback

## Project Structure

```
iOS-keyboard/
├── DictationKeyboard/                 # Main app target
│   ├── Sources/
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   └── ViewController.swift
│   └── Resources/
│       └── Info.plist
├── DictationKeyboardExtension/        # Keyboard extension target
│   ├── Sources/
│   │   ├── DictationManager.swift     # Core speech recognition logic
│   │   ├── WordUtils.swift            # Word parsing and deletion
│   │   ├── KeyboardViewController.swift # Main keyboard controller
│   │   └── UI/
│   │       ├── KeyboardView.swift
│   │       ├── MicrophoneButton.swift
│   │       └── TranscriptionDisplay.swift
│   ├── Resources/
│   │   └── Info.plist
│   └── DictationKeyboardExtension.entitlements
└── README.md
```

## Requirements

- iOS 14.2 or later
- Xcode 12.0 or later
- Swift 5.5+
- Microphone access and speech recognition permissions

## Setup Instructions

### 1. Create Xcode Project

Since this project is structured with source files, you'll need to create an Xcode project to build it:

1. Open Xcode
2. Create a new iOS App project
3. Replace the generated files with the source files from `DictationKeyboard/Sources/`
4. Create a new target: File → New → Target → Keyboard Extension
5. Add the keyboard extension source files from `DictationKeyboardExtension/Sources/`
6. Update the Info.plist files in both targets with the content from this repository

### 2. Configure Project Settings

**Main App Target:**
- Bundle Identifier: `com.yourcompany.dictationkeyboard`
- Minimum Deployment Target: iOS 14.2

**Keyboard Extension Target:**
- Bundle Identifier: `com.yourcompany.dictationkeyboard.keyboard`
- Minimum Deployment Target: iOS 14.2
- Add Entitlements file: `DictationKeyboardExtension.entitlements`

### 3. Add Required Permissions

In the keyboard extension's Info.plist, ensure these keys are present:

```
NSSpeechRecognitionUsageDescription: "This keyboard needs speech recognition permission to transcribe your voice into text."
NSMicrophoneUsageDescription: "This keyboard needs microphone access to record your voice for dictation."
```

### 4. Build and Run

1. Select the main app target
2. Choose your simulator or device
3. Build and run (⌘R)
4. Once installed, go to Settings > General > Keyboard > Keyboards
5. Add "Dictation Keyboard" to enabled keyboards
6. Grant microphone and speech recognition permissions when prompted

## Usage

1. Open any text input field (Notes, Messages, Mail, etc.)
2. Switch to the Dictation Keyboard
3. Tap the large microphone button to start recording
4. Speak naturally - text appears in real-time
5. Tap the microphone button again to stop and insert the text
6. Use "Delete Word" button to remove the last word from the current recording

## Architecture

### DictationManager
Handles all speech recognition logic:
- Manages `SFSpeechRecognizer` lifecycle
- Captures audio via `AVAudioEngine`
- Processes transcription in real-time
- Provides word deletion functionality

### KeyboardViewController
Main keyboard extension controller:
- Conforms to `UIInputViewController`
- Coordinates between DictationManager and UI
- Inserts transcribed text into host applications

### UI Components
- **MicrophoneButton**: Large, animated button with recording state indicator
- **TranscriptionDisplay**: Real-time text display with auto-scrolling
- **KeyboardView**: Main layout organizing all UI elements

## Permissions

This keyboard requires:
- **Microphone Access**: To record voice input
- **Speech Recognition**: To convert audio to text
- **Full Access**: May be required on iOS 14.3+ for some features

## Testing

### Manual Testing Checklist

- [ ] Microphone button starts recording with visual feedback
- [ ] Transcription updates in real-time as you speak
- [ ] Delete button removes last word correctly
- [ ] Multiple taps delete multiple words in sequence
- [ ] Text inserts correctly in various apps (Notes, Messages, Mail, Search)
- [ ] Permission prompts appear on first launch
- [ ] Long transcriptions don't cause crashes
- [ ] Audio session doesn't interfere with app audio

### Test Scenarios

1. **Basic Dictation**: Say "Hello world" → verify text appears
2. **Word Deletion**: Say "Hello world test" → tap delete → should show "Hello world "
3. **Multiple Deletions**: Rapid delete button taps work correctly
4. **App Compatibility**: Test in Notes, Messages, Mail, Safari search, etc.
5. **Permissions**: Test on fresh install and after denying/granting permissions

## Troubleshooting

### Keyboard Not Appearing
- Ensure the extension is enabled in Settings > General > Keyboard > Keyboards
- Restart the device if needed

### Speech Recognition Not Working
- Check that microphone permissions are granted
- Verify speech recognition is available (may not work on all simulators)
- Ensure internet connection is available

### Text Not Inserting
- Verify the host app supports text input
- Check that the extension has full access enabled (if required)

## Future Enhancements

- Visual recording timer
- Undo/redo functionality
- Multiple language support
- Punctuation recognition
- Custom sensitivity settings
- Confidence score display

## License

This project is provided as-is for educational and personal use.

## Support

For issues or questions, refer to the Apple documentation on:
- [Custom Keyboards](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Keyboard.html)
- [Speech Framework](https://developer.apple.com/documentation/speech)
