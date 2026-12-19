import Foundation
import Testing

/// Vérifie le catalogue source `Localizable.xcstrings` (lu depuis les sources du dépôt).
@Suite("Localisation")
struct LocalizationTests {

    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()

    private static var catalogURL: URL {
        root.appendingPathComponent("CamparNiv/Resources/Localizable.xcstrings")
    }

    private static func loadCatalog() throws -> (source: String, strings: [String: [String: Any]]) {
        let data = try Data(contentsOf: catalogURL)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let source = json["sourceLanguage"] as? String ?? "fr"
        let strings = json["strings"] as? [String: [String: Any]] ?? [:]
        return (source, strings)
    }

    private static func value(_ entry: [String: Any], _ language: String) -> String? {
        let localizations = entry["localizations"] as? [String: Any]
        let loc = localizations?[language] as? [String: Any]
        let unit = loc?["stringUnit"] as? [String: Any]
        if let value = unit?["value"] as? String { return value }
        // Variantes (pluriels) : une valeur non vide suffit.
        if let variations = loc?["variations"] as? [String: Any] {
            let text = String(describing: variations)
            return text.isEmpty ? nil : text
        }
        return nil
    }

    @Test("Chaque clé a une valeur fr (ou en est la langue source) et une traduction en non vide")
    func everyKeyIsTranslated() throws {
        let (source, strings) = try Self.loadCatalog()
        for (key, entry) in strings {
            if entry["shouldTranslate"] as? Bool == false { continue }
            let fr = Self.value(entry, "fr")
            #expect(
                source == "fr" || !(fr ?? "").isEmpty,
                "Valeur fr manquante pour « \(key) »"
            )
            let en = Self.value(entry, "en")
            #expect(!(en ?? "").isEmpty, "Traduction en manquante pour « \(key) »")
        }
    }

    @Test("Les textes littéraux des vues existent dans le catalogue")
    func viewLiteralsAreInCatalog() throws {
        let (_, strings) = try Self.loadCatalog()
        let viewsURL = Self.root.appendingPathComponent("CamparNiv/Views")
        let files = try FileManager.default
            .contentsOfDirectory(at: viewsURL, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
        #expect(!files.isEmpty)

        let opener = try NSRegularExpression(
            pattern: #"(?:\bText|\bLabel|\bButton|\.navigationTitle|\bSection|\bLabeledContent|String\(localized:)\s*\(\s*""#
        )
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            let range = NSRange(source.startIndex..., in: source)
            for match in opener.matches(in: source, range: range) {
                guard let r = Range(match.range, in: source),
                      let literal = Self.catalogKey(in: source, from: r.upperBound)
                else { continue }
                guard literal.contains(where: \.isLetter) else { continue }
                #expect(
                    strings[literal] != nil,
                    "« \(literal) » (\(file.lastPathComponent)) absent du catalogue"
                )
            }
        }
    }

    /// Lit un littéral Swift à partir de `index` (juste après le guillemet
    /// ouvrant) et renvoie la clé de catalogue correspondante : chaque
    /// interpolation `\(x, specifier: "%.1f")` devient `%.1f`, et `\(x)`
    /// devient `%@`. Renvoie nil si le littéral n'est pas terminé.
    static func catalogKey(in source: String, from index: String.Index) -> String? {
        var key = ""
        var i = index
        while i < source.endIndex {
            let c = source[i]
            if c == "\"" { return key }
            if c == "\\" {
                let next = source.index(after: i)
                guard next < source.endIndex else { return nil }
                if source[next] == "(" {
                    // Interpolation : parcourt jusqu'à la parenthèse fermante.
                    var depth = 1
                    var j = source.index(after: next)
                    let exprStart = j
                    var inString = false
                    while j < source.endIndex, depth > 0 {
                        let d = source[j]
                        if d == "\"" { inString.toggle() }
                        if !inString {
                            if d == "(" { depth += 1 }
                            if d == ")" { depth -= 1 }
                        }
                        if depth > 0 { j = source.index(after: j) }
                    }
                    guard j < source.endIndex else { return nil }
                    let expr = source[exprStart..<j]
                    if let spec = expr.range(of: #"specifier:\s*"([^"]*)""#, options: .regularExpression) {
                        let quoted = expr[spec].split(separator: "\"")
                        key += quoted.count > 1 ? String(quoted[1]) : "%@"
                    } else {
                        key += "%@"
                    }
                    i = source.index(after: j)
                    continue
                }
                key.append(source[next])
                i = source.index(after: next)
                continue
            }
            key.append(c)
            i = source.index(after: i)
        }
        return nil
    }
}
