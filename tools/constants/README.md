# Attribute-key code generation

`make generate-constants` uses Weaver to generate source modules from the local
attribute registry. The output contains all registry-defined Splunk-owned
attribute keys across platforms; attributes referenced from the OpenTelemetry
dependency are intentionally omitted.

The generated language modules are:

- TypeScript for JS Web and React Native.
- Kotlin for Android and Kotlin-based native bridge code. Kotlin `const val`
  fields can also be referenced from Java.
- Swift for iOS and Swift-based native bridge code.
- Dart for Flutter.

The modules are written under `generated/constants/`. They contain string
constants for attribute keys, including the documented base key for dynamic
template attributes. The generated package sources are checked in so agent
repositories can consume them. Build and publication metadata can be added when
the package coordinates and distribution path are agreed.
