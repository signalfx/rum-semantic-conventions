# Splunk RUM semantic conventions

<!-- TODO(GDI): Add a public build-status badge when GitHub CI is configured. -->
<!-- TODO(GDI): Add a badge for the supported GDI specification version. -->

## Goal

This repository is intended to be the shared, reviewable semantic contract for
the telemetry signals produced by Splunk RUM agents. It models the spans,
LogRecord events, and attributes emitted by the agents and their instrumentations.

The goal is to describe and maintain that contract. It is not to prescribe how
each team should implement or organize its work.

## Contents

- `model/` contains the Weaver v2 semantic-convention model. Splunk extension
  attributes are defined locally, while OpenTelemetry attributes are referenced
  from the pinned upstream registry.
- `docs/registry/` contains generated Markdown reference pages for the model,
  organized by namespace ([browse the registry](docs/registry/README.md)).
- `tools/` contains Weaver manifest rendering and code-generation tools.
- `generated/constants/` contains language-specific source modules for local
  Splunk-owned attribute keys.
- `versions.env` is the single version lock for Weaver, its documentation
  templates, both upstream semantic-convention registries, and the modeled
  agent sources and delegated instrumentation dependencies.

## Getting started

Run these commands from the repository root:

- `make validate-model` validates the YAML files under `model/` with the pinned
  Weaver version.
- `make generate-docs` regenerates the Markdown pages under `docs/registry/`.
- `make generate-constants` regenerates the TypeScript, Kotlin, Swift, and Dart
  attribute-key modules.

## Troubleshooting

- If model validation fails, check the diagnostic and confirm the Weaver version
  in `versions.env`. The Makefile uses the matching local Weaver binary or the
  corresponding Docker image.
- If generated Markdown or constants do not match the model, rerun
  `make generate-docs` and `make generate-constants` and include the updated
  files with the model change.

## Official documentation

See the [Splunk Observability Cloud documentation](https://help.splunk.com/en/splunk-observability-cloud)
for product guidance.

## License

This project is licensed under the [Apache License 2.0](LICENSE).
