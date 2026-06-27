APP_NAME := Browservice
BAR      := $(APP_NAME).bar
PLATFORM ?= arm

.PHONY: all build build-debug build-release package package-debug package-release clean distclean sign

all: package-release

build: build-release

build-debug:
	$(MAKE) -C $(PLATFORM) debug

build-release:
	$(MAKE) -C $(PLATFORM) release

package: package-release

package-debug: build-debug
	blackberry-nativepackager -devMode -package $(BAR) bar-descriptor.xml -configuration Device-Debug

package-release: build-release
	blackberry-nativepackager -devMode -package $(BAR) bar-descriptor.xml -configuration Device-Release

clean:
	-$(MAKE) -C arm clean
	-rm -f $(BAR)

distclean:
	-$(MAKE) -C arm distclean
	-rm -f $(BAR)

sign:
	$(error Signing is intentionally disabled for this local make build)

