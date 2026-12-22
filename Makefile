.PHONY: test test-lua test-py

# The ct tests run too when the CheckThat tools are installed; manual CI runs the full set.
test: test-lua test-py
	@if command -v "$(CT)" >/dev/null 2>&1; then $(MAKE) --no-print-directory test-ct; else echo "skip  ct tests: $(CT) not found"; fi

# luajit tests/run.lua [pattern] runs a subset, e.g. luajit tests/run.lua nav
test-lua:
	@luajit tests/run.lua

test-py:
	@PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tools -p 'test_*.py' -v

# The installed CheckThat tools (AGENTS.md, CheckThat). make test and make check never need them.
CT ?= ct

.PHONY: test-ct
# The whole-addon tests in CheckThat's fake client, on Classic Era and WoW Forever.
test-ct:
	@command -v "$(CT)" >/dev/null 2>&1 || { echo "test-ct: no CheckThat tools ($(CT) not found); see CONTRIBUTING.md, or set CT=<path to ct>" >&2; exit 1; }
	@"$(CT)" test ClosestVendor --tests tests/ct

.PHONY: plan
# The in-game test plans.
# The core plan, then any feature plans (AGENTS.md, CheckThat). Each gets its own build/<name>.ct.
PLANS ?= plans/closestvendor.yaml plans/closestvendor.merchant.yaml plans/closestvendor.presentation.yaml plans/closestvendor.profiles.yaml
plan:
	@command -v "$(CT)" >/dev/null 2>&1 || { echo "plan: no CheckThat tools ($(CT) not found); install them with make install-skill BIN_DIR=\$$HOME/bin in CheckThat, or set CT=<path to ct>" >&2; exit 1; }
	@mkdir -p build
	@set -e; for plan in $(PLANS); do \
		name=$$(basename "$$plan" .yaml); \
		echo "== $$plan"; \
		"$(CT)" validate "$$plan" --strict --addon-src ClosestVendor; \
		"$(CT)" compile "$$plan" -o "build/$$name.ct"; \
		"$(CT)" replay-flow "$$plan"; \
		"$(CT)" lines "$$plan" --addon-src ClosestVendor --strict; \
		"$(CT)" offline "$$plan" --addons . --client both; \
	done

.PHONY: review-presentation review-core review-profiles
review-profiles: REVIEW_PLAN = closestvendor.profiles
review-presentation: REVIEW_PLAN = closestvendor.presentation
review-core: REVIEW_PLAN = closestvendor
# check-plan reads the scenario suite inside the addon, outside the shipped package.
review-presentation review-core review-profiles:
	@mkdir -p build
	@set -e; stage=$$(mktemp -d build/presentation.XXXXXX); \
		trap 'rm -rf "$$stage"' EXIT; \
	mkdir "$$stage/tests"; cp tests/ct/test_load.lua "$$stage/tests/"; \
		cp -R ClosestVendor "$$stage/"; \
		mkdir "$$stage/ClosestVendor/tests"; \
		cp tests/ct/test_profiles_plan.lua tests/ct/test_core.lua tests/ct/test_presentation.lua tests/ct/scenarios.json tests/ct/faults.json "$$stage/ClosestVendor/tests/"; \
		"$(CT)" check-plan --ui-source "$$stage/ClosestVendor" plans/$(REVIEW_PLAN).yaml --out build/$(@:review-%=%).review.json

.PHONY: check
# The same checks the release workflow runs.
check:
	@for toc in ClosestVendor/ClosestVendor_*.toc; do sh tools/check-toc.sh "$$toc" || exit 1; done
	@sh tools/check-tocs-match.sh
	@sh tools/check-version.sh

.PHONY: test-fast ci smoke integration test-full
test-fast:
	@for file in tests/test_*.lua; do test "$$file" != "tests/$$FOCUS" || exit 0; done; echo "Use make test-fast FOCUS=test_adapter.lua"; exit 1
	@luajit tests/run.lua "tests/$$FOCUS"

ci: check test-lua test-py smoke

# Load only packaged code so untracked local files cannot hide missing dependencies.
smoke:
	@set -e; stage=$$(mktemp -d); \
	trap 'rm -rf "$$stage"' EXIT; \
	mkdir "$$stage/tests"; cp tests/ct/test_load.lua "$$stage/tests/"; \
	git ls-files -z ClosestVendor > "$$stage/manifest"; \
	tar -cf "$$stage/addon.tar" --null -T "$$stage/manifest"; \
	tar -xf "$$stage/addon.tar" -C "$$stage"; \
	"$(CT)" test "$$stage/ClosestVendor" --tests "$$stage/tests" --client both --name "a fresh account loads with its modules"

integration: test-ct plan

test-full: test-lua test-py integration

include tools/verification.mk
