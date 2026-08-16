import Foundation
import Speech
import AVFoundation

protocol DictationManagerDelegate: AnyObject {
    func dictationDidUpdateTranscription(_ text: String)
    func dictationDidFinish(with text: String)
    func dictationDidFail(with error: Error)
    func dictationDidChangeRecordingState(_ isRecording: Bool)
}

class DictationManager: NSObject, SFSpeechRecognizerDelegate {
    weak var delegate: DictationManagerDelegate?

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    private var currentTranscription = ""
    private(set) var isRecording = false

    override init() {
        super.init()
        speechRecognizer?.delegate = self
    }

    func requestSpeechRecognitionAuthorization() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    print("Speech recognition authorized")
                case .denied:
                    print("Speech recognition denied by user")
                    self?.delegate?.dictationDidFail(with: DictationError.authorizationDenied)
                case .restricted:
                    print("Speech recognition restricted")
                    self?.delegate?.dictationDidFail(with: DictationError.authorizationRestricted)
                case .notDetermined:
                    print("Speech recognition not determined")
                @unknown default:
                    break
                }
            }
        }
    }

    func startDictation() {
        guard !isRecording else { return }

        let authStatus = SFSpeechRecognizer.authorizationStatus()
        guard authStatus == .authorized else {
            delegate?.dictationDidFail(with: DictationError.notAuthorized)
            return
        }

        guard speechRecognizer?.isAvailable ?? false else {
            delegate?.dictationDidFail(with: DictationError.speechRecognitionNotAvailable)
            return
        }

        do {
            try setupAudioSession()
            currentTranscription = ""
            isRecording = true
            delegate?.dictationDidChangeRecordingState(true)

            try startSpeechRecognition()
        } catch {
            isRecording = false
            delegate?.dictationDidFail(with: error)
        }
    }

    func stopDictation() {
        guard isRecording else { return }

        isRecording = false
        audioEngine.stop()
        recognitionRequest?.endAudio()

        if let task = recognitionTask, !task.isFinishing {
            task.cancel()
        }

        delegate?.dictationDidChangeRecordingState(false)
        delegate?.dictationDidFinish(with: currentTranscription)
    }

    func deleteLastWord() {
        currentTranscription = WordUtils.deleteLastWord(from: currentTranscription)
        delegate?.dictationDidUpdateTranscription(currentTranscription)
    }

    func getText() -> String {
        return currentTranscription
    }

    private func setupAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()
    }

    private func startSpeechRecognition() throws {
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()

        guard let recognitionRequest = recognitionRequest else {
            throw DictationError.audioEngineError
        }

        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            if let error = error {
                self?.delegate?.dictationDidFail(with: error)
                return
            }

            if let result = result {
                self?.currentTranscription = result.bestTranscription.formattedString
                self?.delegate?.dictationDidUpdateTranscription(self?.currentTranscription ?? "")
            }
        }
    }

    enum DictationError: LocalizedError {
        case authorizationDenied
        case authorizationRestricted
        case notAuthorized
        case speechRecognitionNotAvailable
        case audioEngineError

        var errorDescription: String? {
            switch self {
            case .authorizationDenied:
                return "Speech recognition permission was denied"
            case .authorizationRestricted:
                return "Speech recognition is restricted"
            case .notAuthorized:
                return "Speech recognition is not authorized"
            case .speechRecognitionNotAvailable:
                return "Speech recognition is not available"
            case .audioEngineError:
                return "Failed to start audio engine"
            }
        }
    }
}
