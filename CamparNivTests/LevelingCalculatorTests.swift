import Testing
@testable import CamparNiv

/// Générateur pseudo-aléatoire à graine fixe (SplitMix64) : jeux de valeurs reproductibles.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

struct LevelingCase: Sendable, CustomTestStringConvertible {
    let pitch: Double
    let roll: Double
    let wheelbase: Double
    let track: Double

    var testDescription: String {
        "pitch \(pitch), roll \(roll), empattement \(wheelbase), voie \(track)"
    }
}

private func randomCases(count: Int = 200, seed: UInt64 = 20_260_101) -> [LevelingCase] {
    var generator = SeededGenerator(seed: seed)
    return (0..<count).map { _ in
        LevelingCase(
            pitch: Double.random(in: -10...10, using: &generator),
            roll: Double.random(in: -10...10, using: &generator),
            wheelbase: Double.random(in: 1.5...8.0, using: &generator),
            track: Double.random(in: 1.0...3.0, using: &generator)
        )
    }
}

private func heights(_ c: LevelingCase) -> WheelHeights {
    LevelingCalculator.heights(
        pitch: c.pitch, roll: c.roll, wheelbase: c.wheelbase, track: c.track
    )
}

private func values(_ h: WheelHeights) -> [Double] {
    [h.frontLeft, h.frontRight, h.rearLeft, h.rearRight]
}

struct ReferenceCase: Sendable, CustomTestStringConvertible {
    let pitch: Double
    let roll: Double
    let expected: [Double]  // AV G, AV D, AR G, AR D

    var testDescription: String { "pitch \(pitch), roll \(roll)" }
}

@Suite("Calcul des hauteurs de cales")
struct LevelingCalculatorTests {

    static let references: [ReferenceCase] = [
        ReferenceCase(pitch: 0, roll: 0, expected: [0, 0, 0, 0]),
        ReferenceCase(pitch: 1, roll: 0, expected: [0, 0, 6.98, 6.98]),
        ReferenceCase(pitch: -1, roll: 0, expected: [6.98, 6.98, 0, 0]),
        ReferenceCase(pitch: 0, roll: 1, expected: [0, 3.14, 0, 3.14]),
        ReferenceCase(pitch: 1, roll: 1, expected: [0, 3.14, 6.98, 10.12]),
    ]

    @Test("Tableau de référence (empattement 4,00 m, voie 1,80 m)", arguments: references)
    func reference(_ reference: ReferenceCase) {
        let result = values(
            LevelingCalculator.heights(
                pitch: reference.pitch, roll: reference.roll, wheelbase: 4.00, track: 1.80
            )
        )
        for (actual, expected) in zip(result, reference.expected) {
            #expect(abs(actual - expected) <= 0.01)
        }
    }

    @Test("Toutes les hauteurs sont positives ou nulles", arguments: randomCases())
    func heightsAreNonNegative(_ c: LevelingCase) {
        #expect(values(heights(c)).allSatisfy { $0 >= 0 })
    }

    @Test("La roue la plus haute vaut exactement 0", arguments: randomCases())
    func minimumIsZero(_ c: LevelingCase) {
        #expect(values(heights(c)).min() == 0)
    }

    @Test("Inverser les deux angles échange les roues en diagonale", arguments: randomCases())
    func invertingAnglesSwapsDiagonals(_ c: LevelingCase) {
        let direct = heights(c)
        let inverted = heights(
            LevelingCase(pitch: -c.pitch, roll: -c.roll, wheelbase: c.wheelbase, track: c.track)
        )
        #expect(abs(inverted.frontLeft - direct.rearRight) < 1e-9)
        #expect(abs(inverted.rearRight - direct.frontLeft) < 1e-9)
        #expect(abs(inverted.frontRight - direct.rearLeft) < 1e-9)
        #expect(abs(inverted.rearLeft - direct.frontRight) < 1e-9)
    }

    @Test("Doubler l'empattement double l'écart avant/arrière", arguments: randomCases())
    func doublingWheelbaseDoublesFrontRearGap(_ c: LevelingCase) {
        let single = heights(c)
        let doubled = heights(
            LevelingCase(pitch: c.pitch, roll: c.roll, wheelbase: c.wheelbase * 2, track: c.track)
        )
        let gap = single.frontLeft - single.rearLeft
        let doubledGap = doubled.frontLeft - doubled.rearLeft
        #expect(abs(doubledGap - 2 * gap) < 1e-9)
    }

    @Test("Seuil horizontal : vrai sous 0,5° sur les deux axes",
          arguments: [(0.0, 0.0), (0.49, 0.0), (-0.49, 0.0), (0.0, 0.49), (0.0, -0.49), (0.49, -0.49)])
    func horizontalBelowThreshold(_ angles: (Double, Double)) {
        #expect(LevelingCalculator.isHorizontal(pitch: angles.0, roll: angles.1))
    }

    @Test("Seuil horizontal : faux à 0,5° sur l'un ou l'autre axe",
          arguments: [(0.5, 0.0), (-0.5, 0.0), (0.0, 0.5), (0.0, -0.5), (0.5, 0.5), (0.1, -0.5)])
    func notHorizontalAtThreshold(_ angles: (Double, Double)) {
        #expect(!LevelingCalculator.isHorizontal(pitch: angles.0, roll: angles.1))
    }
}
