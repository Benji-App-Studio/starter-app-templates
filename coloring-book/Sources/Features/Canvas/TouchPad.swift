import UIKit

/// The UIKit view under the canvas gestures. One finger draws or taps; two fingers pinch and pan;
/// a two-finger tap undoes and a three-finger tap redoes. Points are measured from the centre.
final class TouchPad: UIView, UIGestureRecognizerDelegate {
    var onBegin: (CGPoint) -> Void = { _ in }
    var onMove: (CGPoint) -> Void = { _ in }
    /// The finger lifted. `isTap` is true when it barely moved.
    var onEnd: (CGPoint, Bool) -> Void = { _, _ in }
    var onCancel: () -> Void = {}
    var onZoom: (CGFloat, CGPoint) -> Void = { _, _ in }
    var onPan: (CGPoint) -> Void = { _ in }
    var onTwoFingerTap: () -> Void = {}
    var onThreeFingerTap: () -> Void = {}

    private var drawingTouch: UITouch?
    private var startPoint = CGPoint.zero
    private var travelled: CGFloat = 0
    private var lastPoint = CGPoint.zero
    /// True once the fingers on the page have zoomed or panned, so lifting them is not a tap.
    private var didTransform = false
    /// Movement under this many points still counts as a tap.
    private let tapSlop: CGFloat = 10

    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = true
        backgroundColor = .clear

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(pinched))
        let pan = UIPanGestureRecognizer(target: self, action: #selector(panned))
        pan.minimumNumberOfTouches = 2
        let twoTap = UITapGestureRecognizer(target: self, action: #selector(twoTapped))
        twoTap.numberOfTouchesRequired = 2
        let threeTap = UITapGestureRecognizer(target: self, action: #selector(threeTapped))
        threeTap.numberOfTouchesRequired = 3
        for recognizer in [pinch, pan, twoTap, threeTap] {
            recognizer.cancelsTouchesInView = false
            recognizer.delaysTouchesBegan = false
            recognizer.delaysTouchesEnded = false
            recognizer.delegate = self
            addGestureRecognizer(recognizer)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("TouchPad is created in code")
    }

    private func centered(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x - bounds.midX, y: point.y - bounds.midY)
    }

    // MARK: One finger

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let all = event?.allTouches?.filter { $0.phase != .ended && $0.phase != .cancelled } ?? []
        if all.count == touches.count { didTransform = false }
        if all.count == 1, let touch = touches.first, drawingTouch == nil {
            drawingTouch = touch
            startPoint = touch.location(in: self)
            lastPoint = startPoint
            travelled = 0
            onBegin(centered(startPoint))
        } else if drawingTouch != nil {
            // A second finger landed: this is a zoom, not a stroke.
            drawingTouch = nil
            onCancel()
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = drawingTouch, touches.contains(touch) else { return }
        for sample in event?.coalescedTouches(for: touch) ?? [touch] {
            let point = sample.location(in: self)
            travelled += hypot(point.x - lastPoint.x, point.y - lastPoint.y)
            lastPoint = point
            onMove(centered(point))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = drawingTouch, touches.contains(touch) else { return }
        drawingTouch = nil
        onEnd(centered(touch.location(in: self)), travelled < tapSlop)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = drawingTouch, touches.contains(touch) else { return }
        drawingTouch = nil
        onCancel()
    }

    // MARK: Two and three fingers

    @objc private func pinched(_ recognizer: UIPinchGestureRecognizer) {
        guard recognizer.state == .changed else { return }
        if abs(recognizer.scale - 1) > 0.02 { didTransform = true }
        onZoom(recognizer.scale, centered(recognizer.location(in: self)))
        recognizer.scale = 1
    }

    @objc private func panned(_ recognizer: UIPanGestureRecognizer) {
        guard recognizer.state == .changed else { return }
        didTransform = true
        onPan(recognizer.translation(in: self))
        recognizer.setTranslation(.zero, in: self)
    }

    @objc private func twoTapped() {
        if !didTransform { onTwoFingerTap() }
    }

    @objc private func threeTapped() {
        if !didTransform { onThreeFingerTap() }
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        true
    }
}
