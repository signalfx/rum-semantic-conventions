# Generated semantic-convention documentation

The Markdown pages under `registry/` are generated from `model/` with the
OpenTelemetry Weaver Markdown templates. Each namespace page groups the
attributes and signal conventions defined in that namespace. Start at
[`registry/README.md`](registry/README.md).

To regenerate the pages after changing the model, update the Weaver or template
pins in the repository-root `versions.env` when needed, then run:

```sh
make generate-docs
```

The target uses the pinned Weaver version and pinned OpenTelemetry Weaver
Markdown templates. Commit the generated Markdown together with the model
change that produced it. Resource and span attribute groups are validation
inputs and are not published as standalone pages by the upstream template
package.
