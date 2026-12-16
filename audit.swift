import Foundation

struct Shipment: Decodable {
    let id: String
    let milestones: [String]
}

struct AuditError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

func audit(_ shipments: [Shipment]) throws -> [String] {
    let stages = ["packed", "shipped", "delivered"]
    var seen = Set<String>()
    return try shipments.sorted { $0.id < $1.id }.map { shipment in
        let id = shipment.id
        guard !id.isEmpty, id.utf8.allSatisfy({
            (48...57).contains($0) || (65...90).contains($0) || $0 == 45
        }) else {
            throw AuditError(message: "shipment IDs must use uppercase letters, digits, or hyphens")
        }
        guard seen.insert(id).inserted else {
            throw AuditError(message: "duplicate shipment ID: \(id)")
        }
        let expected = Array(stages.prefix(shipment.milestones.count))
        guard shipment.milestones == expected else {
            return "\(id): review milestone sequence"
        }
        if let next = stages.dropFirst(expected.count).first {
            return "\(id): awaiting \(next)"
        }
        return "\(id): complete"
    }
}

do {
    guard CommandLine.arguments.count == 2 else {
        throw AuditError(message: "usage: shipment-audit INPUT.json")
    }
    let url = URL(fileURLWithPath: CommandLine.arguments[1])
    let shipments = try JSONDecoder().decode([Shipment].self, from: Data(contentsOf: url))
    for line in try audit(shipments) {
        print(line)
    }
} catch {
    FileHandle.standardError.write(Data(("error: " + error.localizedDescription + "\n").utf8))
    exit(1)
}
