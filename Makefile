include versions.env

WEAVER ?= weaver
DOCS_REGISTRY_BASE_URL ?= https://github.com/signalfx/rum-semantic-conventions/blob/main/docs/registry

.PHONY: validate-model generate-docs generate-constants check-generated

# Weaver checks the full registry, including every YAML definition under model/.
validate-model:
	ruby tools/render_weaver_manifest.rb
	@set -eu; \
	WEAVER_TEMP_HOME="$$(mktemp -d)"; \
	trap 'rm -rf "$$WEAVER_TEMP_HOME"' EXIT; \
	if command -v "$(WEAVER)" >/dev/null 2>&1 && [ "$$($(WEAVER) --version)" = "weaver $(WEAVER_VERSION)" ]; then \
		env HOME="$$WEAVER_TEMP_HOME" "$(WEAVER)" registry check -r ./model --v2; \
	else \
		docker run --rm -u "$$(id -u):$$(id -g)" -e HOME=/weaver-home \
			-v "$$WEAVER_TEMP_HOME:/weaver-home" -v "$(CURDIR):/workspace" -w /workspace \
			otel/weaver:v$(WEAVER_VERSION) registry check -r ./model --v2; \
	fi

# Generate namespace-organized attribute and signal docs using the pinned
# OpenTelemetry Weaver Packages templates.
generate-docs:
	ruby tools/render_weaver_manifest.rb
	@set -eu; \
	WEAVER_TEMP_HOME="$$(mktemp -d)"; \
	trap 'rm -rf "$$WEAVER_TEMP_HOME"' EXIT; \
	rm -rf ./docs/registry; \
	TEMPLATE_VDIR="$(WEAVER_PACKAGES_REPOSITORY)@$(WEAVER_PACKAGES_COMMIT)[templates/docs]"; \
	if command -v "$(WEAVER)" >/dev/null 2>&1 && [ "$$($(WEAVER) --version)" = "weaver $(WEAVER_VERSION)" ]; then \
		env HOME="$$WEAVER_TEMP_HOME" "$(WEAVER)" registry generate -r ./model --v2 \
			-t "$$TEMPLATE_VDIR" markdown ./docs/registry \
			--param generate_entity_registry=false \
			--param generate_metric_registry=false \
			--param exclude_deprecated=false \
			--param registry_base_url="$(DOCS_REGISTRY_BASE_URL)"; \
	else \
		docker run --rm -u "$$(id -u):$$(id -g)" -e HOME=/weaver-home \
			-v "$$WEAVER_TEMP_HOME:/weaver-home" -v "$(CURDIR):/workspace" -w /workspace \
			otel/weaver:v$(WEAVER_VERSION) registry generate -r ./model --v2 \
			-t "$$TEMPLATE_VDIR" markdown ./docs/registry \
			--param generate_entity_registry=false \
			--param generate_metric_registry=false \
			--param exclude_deprecated=false \
			--param registry_base_url="$(DOCS_REGISTRY_BASE_URL)"; \
	fi

# Generate language-specific attribute-key source files from locally defined
# attributes only. OpenTelemetry keys remain owned by upstream packages.
generate-constants:
	ruby tools/render_weaver_manifest.rb
	@set -eu; \
	WEAVER_TEMP_HOME="$$(mktemp -d)"; \
	trap 'rm -rf "$$WEAVER_TEMP_HOME"' EXIT; \
	rm -rf ./generated/constants; \
	if command -v "$(WEAVER)" >/dev/null 2>&1 && [ "$$($(WEAVER) --version)" = "weaver $(WEAVER_VERSION)" ]; then \
		env HOME="$$WEAVER_TEMP_HOME" "$(WEAVER)" registry generate -r ./model --v2 \
			-t ./tools/constants constants ./generated/constants; \
	else \
		docker run --rm -u "$$(id -u):$$(id -g)" -e HOME=/weaver-home \
			-v "$$WEAVER_TEMP_HOME:/weaver-home" -v "$(CURDIR):/workspace" -w /workspace \
			otel/weaver:v$(WEAVER_VERSION) registry generate -r ./model --v2 \
			-t /workspace/tools/constants constants ./generated/constants; \
	fi

# Regenerate checked-in outputs and fail if the PR did not include them.
check-generated:
	$(MAKE) generate-docs
	$(MAKE) generate-constants
	@if ! git diff --exit-code -- docs/registry generated/constants; then \
		echo "Generated docs or constants are out of date; run make generate-docs and make generate-constants, then commit the outputs."; \
		exit 1; \
	fi
	@untracked="$$(git ls-files --others --exclude-standard -- docs/registry generated/constants)"; \
	if [ -n "$$untracked" ]; then \
		echo "Generated docs or constants are untracked and must be added to the PR:"; \
		echo "$$untracked"; \
		exit 1; \
	fi
