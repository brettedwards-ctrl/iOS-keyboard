import UIKit

class KeyboardViewController: UIInputViewController, DictationManagerDelegate {
    private let keyboardView = KeyboardView()
    private let dictationManager = DictationManager()

    override func viewDidLoad() {
        super.viewDidLoad()

        dictationManager.delegate = self
        dictationManager.requestSpeechRecognitionAuthorization()

        view.addSubview(keyboardView)
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            keyboardView.topAnchor.constraint(equalTo: view.topAnchor),
            keyboardView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            keyboardView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            keyboardView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        setupButtonActions()
    }

    private func setupButtonActions() {
        keyboardView.microphoneButton.addTarget(self, action: #selector(microphoneTapped), for: .touchUpInside)
        keyboardView.deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
    }

    @objc private func microphoneTapped() {
        if dictationManager.isRecording {
            dictationManager.stopDictation()
        } else {
            dictationManager.startDictation()
        }
    }

    @objc private func deleteTapped() {
        dictationManager.deleteLastWord()
    }

    func dictationDidUpdateTranscription(_ text: String) {
        DispatchQueue.main.async {
            self.keyboardView.transcriptionDisplay.setTranscription(text)
        }
    }

    func dictationDidFinish(with text: String) {
        DispatchQueue.main.async {
            if !text.isEmpty {
                self.textDocumentProxy.insertText(text)
            }
            self.keyboardView.transcriptionDisplay.clear()
            self.keyboardView.microphoneButton.setRecording(false)
        }
    }

    func dictationDidFail(with error: Error) {
        DispatchQueue.main.async {
            self.keyboardView.transcriptionDisplay.setTranscription("Error: \(error.localizedDescription)")
            self.keyboardView.microphoneButton.setRecording(false)
        }
    }

    func dictationDidChangeRecordingState(_ isRecording: Bool) {
        DispatchQueue.main.async {
            self.keyboardView.microphoneButton.setRecording(isRecording)
        }
    }
}
