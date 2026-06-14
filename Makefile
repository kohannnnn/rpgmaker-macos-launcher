.PHONY: format format-check lint check-tools

SWIFTFORMAT ?= swiftformat
SWIFTLINT ?= swiftlint

check-tools:
	@command -v $(SWIFTFORMAT) >/dev/null || (echo "SwiftFormat is required: brew install swiftformat" && exit 1)
	@command -v $(SWIFTLINT) >/dev/null || (echo "SwiftLint is required: brew install swiftlint" && exit 1)

format: check-tools
	$(SWIFTFORMAT) --cache ignore .

format-check: check-tools
	$(SWIFTFORMAT) --cache ignore --lint .

lint: format-check
	$(SWIFTLINT) lint
