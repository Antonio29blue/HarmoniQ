//
//  QuantumModels.swift
//  HarmoniQ
//
//  Created by Noguerón Méndez José Antonio  on 16/10/25.
//

import Foundation

public struct QuantumComputer: Codable, Sendable, Equatable {
    public let name: String
    public let status: String
    public let model: String
    public init(name: String, status: String, model: String) {
        self.name = name
        self.status = status
        self.model = model
    }
}

public enum AnyCodable: Sendable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case array([AnyCodable])
    case dictionary([String: AnyCodable])
    case null
}

extension AnyCodable: Codable {
    public init(from decoder: Decoder) throws {
        if let container = try? decoder.container(keyedBy: AnyCodingKey.self) {
            var dict: [String: AnyCodable] = [:]
            for key in container.allKeys {
                dict[key.stringValue] = try container.decode(AnyCodable.self, forKey: key)
            }
            self = .dictionary(dict)
            return
        }
        if var container = try? decoder.unkeyedContainer() {
            var arr: [AnyCodable] = []
            while !container.isAtEnd {
                let value = try container.decode(AnyCodable.self)
                arr.append(value)
            }
            self = .array(arr)
            return
        }
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
            return
        }
        if let b = try? container.decode(Bool.self) {
            self = .bool(b)
            return
        }
        if let i = try? container.decode(Int.self) {
            self = .int(i)
            return
        }
        if let d = try? container.decode(Double.self) {
            // Check if d is an integer value
            if floor(d) == d {
                self = .int(Int(d))
            } else {
                self = .double(d)
            }
            return
        }
        if let s = try? container.decode(String.self) {
            self = .string(s)
            return
        }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value")
    }
    
    public func encode(to encoder: Encoder) throws {
        switch self {
        case .string(let s):
            var container = encoder.singleValueContainer()
            try container.encode(s)
        case .int(let i):
            var container = encoder.singleValueContainer()
            try container.encode(i)
        case .double(let d):
            var container = encoder.singleValueContainer()
            try container.encode(d)
        case .bool(let b):
            var container = encoder.singleValueContainer()
            try container.encode(b)
        case .array(let arr):
            var container = encoder.unkeyedContainer()
            for v in arr {
                try container.encode(v)
            }
        case .dictionary(let dict):
            var container = encoder.container(keyedBy: AnyCodingKey.self)
            for (k, v) in dict {
                try container.encode(v, forKey: AnyCodingKey(stringValue: k)!)
            }
        case .null:
            var container = encoder.singleValueContainer()
            try container.encodeNil()
        }
    }
}

fileprivate struct AnyCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init?(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }
    init?(intValue: Int) {
        self.stringValue = "\(intValue)"
        self.intValue = intValue
    }
}

public struct QuantumTask: Sendable, Equatable, Codable {
    public let computer: String
    public let shots: Int
    public let data: [String: AnyCodable]
    public let priority: String?
    public init(computer: String, shots: Int, data: [String: AnyCodable], priority: String? = nil) {
        self.computer = computer
        self.shots = shots
        self.data = data
        self.priority = priority
    }
}

public enum QuantumError: Error, LocalizedError, Sendable, Equatable {
    case notConfigured
    case network(String)
    case invalidResponse
    case unsupported
    case rsaLimitExceeded
    case custom(String)
    
    public var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "HarmoniQ no está configurado. Llama a QuantumService.configure(token:)"
        case .network(let m):
            return "Error de red: \(m)"
        case .invalidResponse:
            return "Respuesta inválida del servicio"
        case .unsupported:
            return "Operación no soportada"
        case .rsaLimitExceeded:
            return "Límite de 512 bits excedido para rsaBreak"
        case .custom(let m):
            return m
        }
    }
}
