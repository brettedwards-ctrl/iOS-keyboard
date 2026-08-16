import UIKit

class MicrophoneButton: UIButton {
    private let micImageView = UIImageView()
    private let pulseView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .systemBlue
        layer.cornerRadius = 60
        clipsToBounds = true

        micImageView.image = UIImage(systemName: "mic.fill")
        micImageView.tintColor = .white
        micImageView.contentMode = .scaleAspectFit
        micImageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(micImageView)

        NSLayoutConstraint.activate([
            micImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            micImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            micImageView.widthAnchor.constraint(equalToConstant: 40),
            micImageView.heightAnchor.constraint(equalToConstant: 40),
        ])

        pulseView.backgroundColor = .systemBlue
        pulseView.layer.cornerRadius = 60
        pulseView.clipsToBounds = true
        pulseView.isHidden = true
        insertSubview(pulseView, belowSubview: micImageView)

        NSLayoutConstraint.activate([
            pulseView.centerXAnchor.constraint(equalTo: centerXAnchor),
            pulseView.centerYAnchor.constraint(equalTo: centerYAnchor),
            pulseView.widthAnchor.constraint(equalTo: widthAnchor),
            pulseView.heightAnchor.constraint(equalTo: heightAnchor),
        ])

        addTarget(self, action: #selector(touchDown), for: .touchDown)
        addTarget(self, action: #selector(touchUpInside), for: .touchUpInside)
        addTarget(self, action: #selector(touchUpOutside), for: .touchUpOutside)
    }

    func setRecording(_ isRecording: Bool, animated: Bool = true) {
        guard isRecording != !pulseView.isHidden else { return }

        if isRecording {
            pulseView.isHidden = false
            if animated {
                animatePulse()
            }
        } else {
            pulseView.isHidden = true
            layer.removeAnimation(forKey: "pulse")
        }
    }

    @objc private func touchDown() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }

        let haptic = UIImpactFeedbackGenerator(style: .light)
        haptic.impactOccurred()
    }

    @objc private func touchUpInside() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform.identity
        }
    }

    @objc private func touchUpOutside() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform.identity
        }
    }

    private func animatePulse() {
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 1.0
        animation.toValue = 0.3
        animation.duration = 1.0
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.repeatCount = .infinity
        animation.autoreverses = true

        pulseView.layer.add(animation, forKey: "pulse")
    }
}
