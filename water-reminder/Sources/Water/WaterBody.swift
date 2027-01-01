import Observation
import SwiftUI

/// The one body of water behind the whole app. Screens only tell it how high to stand and what is poured in;
/// it moves by itself from one frame to the next and is never swapped for another.
@Observable
final class WaterBody {
    /// Who floats on it. Nil: nobody.
    private(set) var friend: Critter?
    /// Where the friend floats, 0 (left) to 1 (right). It swims to `friendPlace`.
    @ObservationIgnored private(set) var friendX: CGFloat = friendHome
    var friendPlace: CGFloat = friendHome { didSet { if !isMoving || friend == nil { friendX = friendPlace } } }
    var friendHeight: CGFloat = 200
    /// A letter drifting on the water.
    var hasBottle = false
    /// Off with Reduce Motion, and when Moving water is off in Me.
    var isMoving = true
    /// True while another page covers the water.
    var isHidden = false
    /// Goes up with each change, so a still picture is drawn again.
    private(set) var revision = 0

    @ObservationIgnored private(set) var surface = WaterSurface()
    /// How high the water stands now: the distance of its surface from the top of the screen, in points.
    @ObservationIgnored private(set) var top: CGFloat = 2000
    @ObservationIgnored private var topSpeed: CGFloat = 0
    @ObservationIgnored private(set) var targetTop: CGFloat = 2000
    @ObservationIgnored private(set) var pours: [Pour] = []
    @ObservationIgnored private(set) var clouds: [Cloud] = []
    @ObservationIgnored private(set) var drops: [Drop] = []
    @ObservationIgnored private(set) var bubbles: [Bubble] = []
    @ObservationIgnored private(set) var clock: TimeInterval = 0
    @ObservationIgnored private(set) var float = FloatState()
    @ObservationIgnored private(set) var bottle = FloatState()
    /// The slope of the surface while the phone is held at an angle.
    private enum FriendState { case floating, leaving, falling }
    @ObservationIgnored private var friendState = FriendState.floating
    /// Who jumps in when the one on the water is gone.
    @ObservationIgnored private var follower: Critter?
    @ObservationIgnored private(set) var bottleX: CGFloat = -0.2
    @ObservationIgnored private var smileEnds: TimeInterval = 0
    @ObservationIgnored private var lastFrame: Date?
    @ObservationIgnored var size = CGSize(width: 400, height: 860)

    /// Above this line nothing of the friend, the bottle or the marks is needed: another page is open.
    var showsFriend = true
    @ObservationIgnored private var isRushing = false

    // MARK: What screens ask for

    /// The water rises over the whole screen. Comes back when everything is under water.
    func flood() async {
        guard isMoving else { return }
        isRushing = true
        targetTop = -70
        surface.push(at: .random(in: 0.2...0.8), by: 260, width: 0.25)
        revision += 1
        for _ in 0..<60 where top > -12 {
            try? await Task.sleep(for: .milliseconds(16))
        }
        isRushing = false
    }

    /// Lets the water run to a new height.
    func stand(at newTop: CGFloat, atOnce: Bool = false) {
        guard atOnce || abs(newTop - targetTop) > 0.5 else { return }
        targetTop = newTop
        if atOnce || !isMoving || top > 1900 { top = newTop; topSpeed = 0 }
        revision += 1
    }

    /// The glass is full: the water swells over the words once and comes back.
    func swell() {
        guard isMoving else { return }
        topSpeed = -1250
        surface.push(at: 0.1, by: 320, width: 0.2)
        surface.push(at: 0.9, by: -320, width: 0.2)
    }

    /// A drink falls in from above.
    func pour(_ color: UInt32, share: Double, at x: CGFloat = pourX) {
        revision += 1
        guard isMoving else { return }
        pours.append(Pour(color: color, x: x, start: clock, length: 0.55 + min(0.7, share * 3)))
    }

    /// A finger on the water, or a drink taken back.
    func stir(at x: CGFloat, by speed: CGFloat = -260) {
        guard isMoving else { return }
        surface.push(at: x, by: speed)
    }

    /// Someone floats here from the first picture on.
    func show(_ critter: Critter?) {
        friendState = .floating
        follower = nil
        guard friend != critter else { return }
        friend = critter
        friendX = friendPlace
        float = FloatState(y: top)
        revision += 1
    }

    /// The friend on the water dives, and then another one jumps in from above. Nil: it only dives.
    func change(to critter: Critter?) {
        guard isMoving else { return show(critter) }
        guard friend != nil else {
            if let critter { drop(critter) }
            return
        }
        follower = critter
        guard friendState != .leaving else { return }
        friendState = .leaving
        float.push(-260)
    }

    /// The water is still running down: nobody is here, and a moment later someone jumps in.
    func welcome(_ critter: Critter) {
        guard isMoving else { return show(critter) }
        show(nil)
        Task {
            try? await Task.sleep(for: .milliseconds(750))
            if friend == nil { drop(critter) }
        }
    }

    private func drop(_ critter: Critter) {
        friend = critter
        friendX = friendPlace
        float = FloatState(y: -friendHeight * 0.4)
        friendState = .falling
        revision += 1
    }

    /// A tap on the friend: down and up again, with a smile.
    func dunk() {
        guard isMoving else { return }
        float.push(420)
        surface.push(at: friendX, by: 200, width: 0.05)
        smile(for: 1.4)
    }

    func smile(for seconds: TimeInterval) { smileEnds = clock + seconds }

    var isSmiling: Bool { isMoving && clock < smileEnds }

    /// How far the eyes are closed, 0 to 1. A blink takes a fifth of a second and comes every four seconds or so.
    var blink: CGFloat {
        guard isMoving else { return 0 }
        let beat = clock.truncatingRemainder(dividingBy: 9.4)
        for start in [3.1, 7.0, 7.34] where beat > start && beat < start + 0.2 {
            return CGFloat(1 - abs((beat - start) / 0.1 - 1))
        }
        return 0
    }

    // MARK: Time

    /// Moves everything on to `date`. Called once for each frame that is drawn.
    func advance(to date: Date) {
        let passed = lastFrame.map { date.timeIntervalSince($0) } ?? 0
        lastFrame = date
        guard isMoving else { settle(); return }
        guard passed > 0 else { return }
        let dt = CGFloat(min(passed, 0.05))
        clock += TimeInterval(dt)
        // A spring without overshoot takes the level to its new height.
        topSpeed += ((targetTop - top) * (isRushing ? 190 : 24) - topSpeed * (isRushing ? 24 : 9.8)) * dt
        top += topSpeed * dt
        movePours(dt)
        surface.advance(by: dt)
        moveDrops(dt)
        moveFriend(dt)
        bottle.follow(height: surfaceY(at: bottleX), slope: slope(at: bottleX), dt: dt)
    }

    private func moveFriend(_ dt: CGFloat) {
        friendX += (friendPlace - friendX) * min(1, dt * 2.6)
        bottleX += ((hasBottle ? Self.bottlePlace : -0.2) - bottleX) * min(1, dt * 1.5)
        let height = surfaceY(at: friendX)
        switch friendState {
        case .floating:
            float.follow(height: height, slope: slope(at: friendX), dt: dt)
        case .leaving:
            float.fall(dt * 0.8)
            guard float.y > size.height + friendHeight * 0.7 else { return }
            friend = nil
            if let next = follower { drop(next) } else { friendState = .floating }
            follower = nil
        case .falling:
            float.fall(dt)
            guard float.y >= height else { return }
            friendState = .floating
            surface.push(at: friendX, by: -1500, width: 0.08)
            smile(for: 2.5)
            splash(at: friendX, height: height)
        }
    }

    private func splash(at x: CGFloat, height: CGFloat) {
        for _ in 0..<26 {
            let side: CGFloat = .random(in: -1...1)
            drops.append(Drop(x: x * size.width + side * friendHeight * 0.3, y: height, color: BeverageCatalog.waterColor,
                              speed: CGSize(width: side * 190, height: .random(in: -520 ... -180)), radius: .random(in: 2...5.5)))
        }
    }

    private func settle() {
        top = targetTop
        topSpeed = 0
        surface.flatten()
        pours = []; clouds = []; drops = []; bubbles = []
        friendState = .floating
        friendX = friendPlace
        bottleX = hasBottle ? Self.bottlePlace : -0.2
        float = FloatState(y: top)
        bottle = FloatState(y: top)
    }

    private func movePours(_ dt: CGFloat) {
        for pour in pours {
            let age = clock - pour.start
            let landing = Pour.fallTime(to: top)
            guard age > landing, age < landing + pour.length else { continue }
            smile(for: 1.1)
            surface.push(at: pour.x, by: -1500 * dt, width: 0.05)
            if Int(age * 40) != Int((age - Double(dt)) * 40) {
                let side: CGFloat = Bool.random() ? 1 : -1
                drops.append(Drop(x: pour.x * size.width, y: top, color: pour.color,
                                  speed: CGSize(width: side * .random(in: 20...150), height: .random(in: -330 ... -130)),
                                  radius: .random(in: 1.5...4.5)))
                bubbles.append(Bubble(x: pour.x * size.width + .random(in: -26...26), y: top + .random(in: 40...170),
                                      radius: .random(in: 2...6)))
            }
            if !clouds.contains(where: { $0.pour == pour.id }) {
                clouds.append(Cloud(pour: pour.id, color: pour.color, x: pour.x, start: clock))
            }
        }
        pours.removeAll { clock - $0.start > Pour.fallTime(to: top) + $0.length + 0.5 }
        clouds.removeAll { clock - $0.start > Cloud.life }
    }

    private func moveDrops(_ dt: CGFloat) {
        for i in drops.indices {
            drops[i].speed.height += 900 * dt
            drops[i].x += drops[i].speed.width * dt
            drops[i].y += drops[i].speed.height * dt
        }
        drops.removeAll { drop in
            guard drop.speed.height > 0, drop.y > surfaceY(at: drop.x / size.width) else { return false }
            surface.push(at: drop.x / size.width, by: -drop.radius * 4, width: 0.02)
            return true
        }
        for i in bubbles.indices { bubbles[i].y -= (26 + bubbles[i].radius * 9) * dt }
        bubbles.removeAll { $0.y < surfaceY(at: $0.x / size.width) + 4 }
    }

    // MARK: Where the surface is

    /// The y of the surface at `x` (0 to 1): level, waves, and a slow swell that never stops.
    func surfaceY(at x: CGFloat) -> CGFloat {
        guard isMoving else { return top }
        let swell = sin(x * 5.2 + clock * 1.1) * 2.6 + sin(x * 9.1 - clock * 1.7) * 1.3
        return top - surface.height(at: x) - swell
    }

    private func slope(at x: CGFloat) -> CGFloat {
        (surfaceY(at: x + 0.06) - surfaceY(at: x - 0.06)) / (size.width * 0.12)
    }

    static let friendHome: CGFloat = 0.785
    static let bottlePlace: CGFloat = 0.3
    static let pourX: CGFloat = 0.575
}
