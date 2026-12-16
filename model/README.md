# Splunk RUM semantic-conventions model

The v2 Weaver registry models spans emitted across the pinned Splunk RUM Web,
iOS, Android, Flutter, and React Native agents, including their OpenTelemetry
base instrumentations. It models LogRecord events that remain LogRecords and
the spans to which ordinary agent LogRecords are translated. Application-defined
event names are described as dynamic span names rather than enumerated as fixed
conventions.

Signal definitions are split by platform under `splunk/rum/`: `web-spans.yaml`,
`ios-spans.yaml`, `ios-events.yaml`, `android-spans.yaml`, `flutter-spans.yaml`,
and `react-native-spans.yaml`. Flutter and React Native forward the Android and
iOS native span families, which are defined once in the Android and iOS files;
their bridge-level span groups describe attributes added to those forwarded
spans too. Weaver does not compose these bridge groups into the shared native
span definitions, so consumers of Flutter or React Native should combine the
corresponding bridge group with the native span contract. The wrapper files
reference the groups on custom event, workflow, and error spans. The shared
Session Replay LogRecord convention is in `session-replay-events.yaml`.

Splunk-owned attribute definitions are under
`attributes/<scope>/<namespace>.yaml`. `common/` contains cross-platform
definitions; `jsweb/`, `ios/`, `android/`, `flutter/`, and `react-native/`
contain platform-specific definitions. Files are grouped by the first key
segment, such as `browser.yaml` for `browser.*` or `splunk.yaml` for `splunk.*`.
Bare keys that are namespace roots, such as `app` or `cls`, share their
namespace file with related dotted keys. Truly unnamespaced keys are in
`other.yaml`.
Resource attribute definitions use this same layout. Cross-namespace groups
are kept separately under `attribute-groups/span/` and
`attribute-groups/resource/`, with one file per platform scope. This lets a
group reference attributes from several namespace files without mixing those
definitions together.
Attributes from OpenTelemetry, including deprecated keys still emitted by
these versions, are referenced from the pinned upstream semantic-conventions
registry through `manifest.yaml`.

`attributes.splunk.rum.web.span.common`,
`attributes.splunk.rum.ios.span.common`, and
`attributes.splunk.rum.android.span.common` are public groups for native-agent
span attributes. `attributes.splunk.rum.flutter.span.common` and
`attributes.splunk.rum.react_native.span.common` describe framework version
attributes added to every span emitted through each bridge. Consumers of
forwarded native spans combine the matching bridge group with the relevant
Android or iOS group. `attributes.splunk.rum.mobile.span.common` captures the
shared session, screen, user, and network attributes used by bridge custom
spans. Values supplied by applications through arbitrary custom attributes
are not enumerated. The Android model does not describe `body` as an agent
span attribute because the reviewed Android agent source adds bodies only to
application-created ordinary LogRecords, not agent-owned records.
Configured DOM `data-*` attributes are represented by a template. Storage
usage detail attributes are also represented as a template because their
suffixes come from the browser at runtime.

## Consumer guidance

Weaver validates the attribute groups but does not automatically compose the
Flutter or React Native bridge groups into the shared Android/iOS span
definitions. When interpreting a forwarded native span, combine the matching
native group and bridge version group:

| App type | Span attribute groups |
| --- | --- |
| Flutter on Android | `attributes.splunk.rum.android.span.common` + `attributes.splunk.rum.flutter.span.common` |
| Flutter on iOS | `attributes.splunk.rum.ios.span.common` + `attributes.splunk.rum.flutter.span.common` |
| React Native on Android | `attributes.splunk.rum.android.span.common` + `attributes.splunk.rum.react_native.span.common` |
| React Native on iOS | `attributes.splunk.rum.ios.span.common` + `attributes.splunk.rum.react_native.span.common` |

This note helps consumers building schemas, documentation, or constants from
the model. Weaver validation itself does not require a separate consumer
section.

`attributes.splunk.rum.web.resource.common`,
`attributes.splunk.rum.ios.resource.common`,
`attributes.splunk.rum.android.resource.common`,
`attributes.splunk.rum.flutter.resource.common`, and
`attributes.splunk.rum.react_native.resource.common` document Resource
attributes. The Flutter and React Native groups combine common Resource keys
with conditional Android/iOS host keys; their notes identify the host-specific
requirements.
Weaver v2 does not define a Resource convention
section or signal, so there is no `resource.yaml` convention to attach this
group to. Resource groups are kept in `attribute-groups/resource/` for
discoverability and future cross-platform consolidation. Public groups are
included in Weaver's generated docs and resolved schema. A downstream Weaver
registry can import the resource group after declaring this registry as a
dependency:

```yaml
imports:
  attribute_groups:
    - attributes.splunk.rum.web.resource.common
```

The imported group can then feed a consumer's resource-constants generation.
An entity definition is not appropriate just to describe these Resource
attributes; entities model independently identifiable objects and their
associations with telemetry.

Requirement levels are assigned to attribute references in groups and spans,
not to the attribute definitions themselves. They reflect whether the pinned
agent always emits a value, emits it when a stated condition holds, emits it by
default when available, or requires explicit opt-in.
In this initial model, no attribute uses `recommended`: each is always emitted,
emitted under an identifiable condition, or gated behind explicit opt-in.

`ios-events.yaml` includes the fixed-name iOS LogRecord events: session start
and Session Replay recording state. `session-replay-events.yaml` describes the
Session Replay data LogRecord shared by iOS, Android, Flutter, and React Native;
Android ordinary agent LogRecords are converted to spans. Custom tracking and
crash-report names come from application or crash metadata at runtime and are
described as dynamic span names. Span-attached events are described in span
notes because Weaver v2 has no structured span-event field.

Update source/tool pins in the repository-root `versions.env`, then run
`make validate-model` to render the manifest and validate every YAML file under
`model/` with the pinned Weaver version. The manifest depends directly on both
the OpenTelemetry client-side registry and the core semantic-conventions
registry; update both pins when changing either upstream source. Regenerate the
reference docs and language-specific Splunk attribute-key modules with
`make generate-docs` and `make generate-constants` after changing the model.
Source repository and commit pins are maintained in the root `versions.env`
file.
