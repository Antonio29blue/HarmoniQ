//
//  QuantumService.swift
//  HarmoniQ
//
//  Created by Noguerón Méndez José Antonio on 16/10/25.
//

import Foundation

public typealias ResultHandler<T> = (Result<T, QuantumError>) -> Void

public actor QuantumService {
    private var token: String?

    public static let shared = QuantumService()

    /// Configura el servicio con un token de acceso.
    public static func configure(token: String) {
        Task.detached {
            await shared.setToken(token)
        }
    }

    private func setToken(_ token: String) {
        self.token = token
    }

    private func requireConfigured() throws {
        if token == nil {
            throw QuantumError.notConfigured
        }
    }

    // MARK: - Método privado para simular retraso de ~150ms
    private func delay() async {
        try? await Task.sleep(nanoseconds: 150_000_000)
    }

    // MARK: - API de instancia

    /// Obtiene la lista de computadores cuánticos disponibles.
    public func getAvailableComputers() async throws -> [QuantumComputer] {
        try requireConfigured()
        await delay()
        return [
            QuantumComputer(name: "qc-1", status: "QX-2000", model: "online"),
            QuantumComputer(name: "qc-2", status: "QX-3000", model: "busy"),
            QuantumComputer(name: "qc-3", status: "QX-1000", model: "offline")
        ]
    }

    /// Envía una tarea cuántica para ser procesada.
    public func send(task: QuantumTask) async throws -> String {
        var hasher = Hasher()
        hasher.combine(task.computer)
        hasher.combine(task.shots)
        for key in task.data.keys.sorted() { hasher.combine(key) }
        if let p = task.priority { hasher.combine(p) }
        let hashValue = hasher.finalize()
        return "task-\(String(abs(hashValue), radix: 16))"
    }

    /// Calcula una aproximación de pi.
    public func pi() async throws -> Double {
        try requireConfigured()
        await delay()
        return 3.1415926535
    }

    /// Clasifica un conjunto de datos con kernel classifier simulado.
    public func kernelClassifier(data: [[String: AnyCodable]]) async throws -> [String] {
        try requireConfigured()
        await delay()
        if data.isEmpty { return [] }
        return data.enumerated().map { index, row in
            if case let .string(lbl)? = row["label"] { return lbl }
            return index % 2 == 0 ? "A" : "B"
        }
    }

    /// Simula romper un RSA con parámetros dados.
    public func rsaBreak(n: String, e: String, data: [String: AnyCodable]) async throws -> String {
        try requireConfigured()
        await delay()
        if n.count > 155 {
            throw QuantumError.rsaLimitExceeded
        }
        return "texto_plano_simulado"
    }

    /// Genera números aleatorios cuánticos simulados.
    public func generateQuantumRandomNumbers(count: Int) async throws -> [Int] {
        try requireConfigured()
        await delay()
        guard count > 0 else { return [] }
        let seed = (token ?? "seed").utf8.reduce(0, { $0 &* 31 &+ UInt64($1) })
        var rng = LCG(seed: seed)
        return (0..<count).map { _ in rng.next() % 1_000_000 }
    }

    /// Elige una opción entre las disponibles usando RNG cuántico simulado.
    public func quantumPick(options: [String]) async throws -> String {
        try requireConfigured()
        await delay()
        guard !options.isEmpty else { return "" }
        let numbers = try await generateQuantumRandomNumbers(count: 1)
        let index = numbers[0] % options.count
        return options[index]
    }

    // MARK: - LCG para números aleatorios simulados

    private struct LCG {
        private var state: UInt64

        init(seed: UInt64) {
            state = seed
            if state == 0 {
                state = 1
            }
        }

        mutating func next() -> Int {
            state = 6364136223846793005 &* state &+ 1
            return Int(state >> 32)
        }
    }

    // MARK: - API estáticos que invocan al actor y devuelven resultados en el hilo principal

    /// Obtiene la lista de computadores cuánticos disponibles.
    public static func getAvailableComputers(completion: @escaping ResultHandler<[QuantumComputer]>) {
        Task {
            do {
                let result = try await shared.getAvailableComputers()
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Envía una tarea cuántica para ser procesada.
    public static func send(task: QuantumTask, completion: @escaping ResultHandler<String>) {
        Task {
            do {
                let result = try await shared.send(task: task)
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Calcula una aproximación de pi.
    public static func pi(completion: @escaping ResultHandler<Double>) {
        Task {
            do {
                let result = try await shared.pi()
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Clasifica un conjunto de datos con kernel classifier simulado.
    public static func kernelClassifier(data: [[String: AnyCodable]], completion: @escaping ResultHandler<[String]>) {
        Task {
            do {
                let result = try await shared.kernelClassifier(data: data)
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Simula romper un RSA con parámetros dados.
    public static func rsaBreak(n: String, e: String, data: [String: AnyCodable], completion: @escaping ResultHandler<String>) {
        Task {
            do {
                let result = try await shared.rsaBreak(n: n, e: e, data: data)
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Genera números aleatorios cuánticos simulados.
    public static func generateQuantumRandomNumbers(count: Int, completion: @escaping ResultHandler<[Int]>) {
        Task {
            do {
                let result = try await shared.generateQuantumRandomNumbers(count: count)
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }

    /// Elige una opción entre las disponibles usando RNG cuántico simulado.
    public static func quantumPick(options: [String], completion: @escaping ResultHandler<String>) {
        Task {
            do {
                let result = try await shared.quantumPick(options: options)
                await MainActor.run {
                    completion(.success(result))
                }
            } catch let error as QuantumError {
                await MainActor.run {
                    completion(.failure(error))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(.notConfigured))
                }
            }
        }
    }
}
