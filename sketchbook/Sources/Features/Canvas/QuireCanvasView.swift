import PencilKit

/// PencilKit canvas sized to one page. Keeps its own undo history per page, fits the page to the
/// view, centres it while zoomed out and moves the paper underlay with the zoom.
final class QuireCanvasView: PKCanvasView {
    let underlay = PageUnderlayView()
    /// Page rectangle in this view's coordinates, reported after every layout, scroll and zoom.
    var onPageFrame: ((CGRect) -> Void)?
    private let history = UndoManager()
    private var fittedSize: CGSize = .zero
    private let margin: CGFloat = 14

    override var undoManager: UndoManager? { history }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        overrideUserInterfaceStyle = .light
        contentInsetAdjustmentBehavior = .never
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        insertSubview(underlay, at: 0)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.size != fittedSize, bounds.width > 0, bounds.height > 0 {
            fittedSize = bounds.size
            fitPage(animated: false)
        }
        if subviews.first !== underlay { sendSubviewToBack(underlay) }
    }

    var fitScale: CGFloat {
        min(
            (bounds.width - margin * 2) / PageGeometry.size.width,
            (bounds.height - margin * 2) / PageGeometry.size.height
        )
    }

    func fitPage(animated: Bool) {
        guard bounds.width > 0 else { return }
        minimumZoomScale = fitScale
        maximumZoomScale = fitScale * 6
        setZoomScale(fitScale, animated: animated)
        syncGeometry()
    }

    /// Content size, centring insets and underlay transform for the current zoom.
    func syncGeometry() {
        let scale = zoomScale
        contentSize = CGSize(width: PageGeometry.size.width * scale, height: PageGeometry.size.height * scale)
        underlay.layer.position = .zero
        underlay.bounds = PageGeometry.bounds
        underlay.transform = CGAffineTransform(scaleX: scale, y: scale)
        underlay.setZoom(scale)
        let insetX = max(0, (bounds.width - contentSize.width) / 2)
        let insetY = max(0, (bounds.height - contentSize.height) / 2)
        let insets = UIEdgeInsets(top: insetY, left: insetX, bottom: insetY, right: insetX)
        if contentInset != insets { contentInset = insets }
        reportPageFrame()
    }

    func reportPageFrame() {
        onPageFrame?(CGRect(x: -contentOffset.x, y: -contentOffset.y, width: contentSize.width, height: contentSize.height))
    }

    func clearHistory() {
        history.removeAllActions()
    }
}
