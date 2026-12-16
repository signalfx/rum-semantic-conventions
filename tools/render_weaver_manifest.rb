#!/usr/bin/env ruby
# Render Weaver's manifest from the single checked-in version lock.

root = File.expand_path('..', __dir__)
pins = {}
File.foreach(File.join(root, 'versions.env')) do |line|
  next if line.strip.empty? || line.lstrip.start_with?('#')

  key, value = line.strip.split('=', 2)
  pins[key] = value
end

required = %w[
  MODEL_SCHEMA_VERSION
  OTEL_SEMCONV_VERSION
  OTEL_SEMCONV_COMMIT
  OTEL_CLIENT_SIDE_SEMCONV_VERSION
  OTEL_CLIENT_SIDE_SEMCONV_COMMIT
]
missing = required.reject { |key| pins[key] && !pins[key].empty? }
abort "Missing version pins: #{missing.join(', ')}" unless missing.empty?

manifest = <<~YAML
  # Generated from ../versions.env by tools/render_weaver_manifest.rb.
  file_format: definition_manifest/2.0
  name: splunk-rum
  description: Semantic conventions for Splunk RUM agents.
  schema_url: https://splunk.com/schemas/rum/#{pins.fetch('MODEL_SCHEMA_VERSION')}
  dependencies:
    - schema_url: https://opentelemetry.io/schemas/client-side-dev/#{pins.fetch('OTEL_CLIENT_SIDE_SEMCONV_VERSION')}
      registry_path: https://github.com/open-telemetry/semantic-conventions-client-side@#{pins.fetch('OTEL_CLIENT_SIDE_SEMCONV_COMMIT')}[model]
    - schema_url: https://opentelemetry.io/schemas/#{pins.fetch('OTEL_SEMCONV_VERSION')}
      registry_path: https://github.com/open-telemetry/semantic-conventions@#{pins.fetch('OTEL_SEMCONV_COMMIT')}[model]
YAML

File.write(File.join(root, 'model', 'manifest.yaml'), manifest)
