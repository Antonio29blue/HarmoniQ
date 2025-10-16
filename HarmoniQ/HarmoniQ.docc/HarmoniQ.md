# ``HarmoniQ``

Una librería Swift para iOS que expone servicios utilitarios de computación/cuántica simulada, pensada para integrarse vía Swift Package Manager e importarse con `import HarmoniQ`.

## Overview

- Instalación (SPM): añade el repositorio a tu proyecto o a `Package.swift`.
- Configuración: llama a `QuantumService.configure(token:)` en el `init` de tu `App`.
- Usa las APIs expuestas para consultar recursos y ejecutar tareas.

### Ejemplo rápido

```swift
import SwiftUI
import HarmoniQ

@main
struct MyQuantumApp: App {
    init() {
        QuantumService.configure(token: "tu_token_aqui")
    }
    var body: some Scene { WindowGroup { Text("Hola, HarmoniQ") } }
}
