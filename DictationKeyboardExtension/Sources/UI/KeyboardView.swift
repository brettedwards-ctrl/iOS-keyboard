import UIKit

class KeyboardView: UIView {
    let transcriptionDisplay = TranscriptionDisplay()
    let microphoneButton = MicrophoneButton()
    let deleteButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayout()
    }

    private func setupLayout() {
        backgroundColor = .systemBackground

        addSubview(transcriptionDisplay)
        addSubview(microphoneButton)
        addSubview(deleteButton)

        transcriptionDisplay.translatesAutoresizingMaskIntoConstraints = false
        microphoneButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.translatesAutoresizingMaskIntoConstraints = false

        setupTranscriptionDisplay()
        setupMicrophoneButton()
        setupDeleteButton()
    }

    private func setupTranscriptionDisplay() {
        NSLayoutConstraint.activate([
            transcriptionDisplay.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            transcriptionDisplay.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            transcriptionDisplay.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            transcriptionDisplay.heightAnchor.constraint(equalToConstant: 120),
        ])
    }

    private func setupMicrophoneButton() {
        NSLayoutConstraint.activate([
            microphoneButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            microphoneButton.topAnchor.constraint(equalTo: transcriptionDisplay.bottomAnchor, constant: 24),
            microphoneButton.widthAnchor.constraint(equalToConstant: 120),
            microphoneButton.heightAnchor.constraint(equalToConstant: 120),
        ])
    }

    private func setupDeleteButton() {
        deleteButton.setTitle("Delete Word", for: .normal)
        deleteButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        deleteButton.backgroundColor = .systemRed
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.layer.cornerRadius = 8
        deleteButton.clipsToBounds = true

        NSLayoutConstraint.activate([
            deleteButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            deleteButton.topAnchor.constraint(equalTo: microphoneButton.bottomAnchor, constant: 24),
            deleteButton.widthAnchor.constraint(equalToConstant: 150),
            deleteButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }
}
