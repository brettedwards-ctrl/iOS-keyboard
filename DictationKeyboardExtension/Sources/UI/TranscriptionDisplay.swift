import UIKit

class TranscriptionDisplay: UITextView {
    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        isEditable = false
        isSelectable = false
        font = UIFont.systemFont(ofSize: 18, weight: .regular)
        textColor = .label
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 8
        textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        clipsToBounds = true

        isScrollEnabled = true
        bounces = false

        text = "Tap microphone to start dictation"
        textColor = .secondaryLabel
    }

    func setTranscription(_ text: String) {
        if text.isEmpty {
            self.text = "Tap microphone to start dictation"
            textColor = .secondaryLabel
        } else {
            self.text = text
            textColor = .label
            scrollToBottom()
        }
    }

    func clear() {
        text = "Tap microphone to start dictation"
        textColor = .secondaryLabel
    }

    private func scrollToBottom() {
        let range = NSRange(location: (text as NSString).length - 1, length: 1)
        layoutManager.ensureLayout(for: textContainer)
        scrollRangeToVisible(range)
    }
}
