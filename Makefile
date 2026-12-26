# macOS (Apple Silicon): make -j8  -> build/RAINRUNNER.app
RL=third_party/raylib_src
MIN=-mmacosx-version-min=12.0 -arch arm64
RLF=-O2 $(MIN) -DPLATFORM_DESKTOP -DPLATFORM_DESKTOP_GLFW -DGRAPHICS_API_OPENGL_33 -DSUPPORT_FILEFORMAT_JPG=1 -DGL_SILENCE_DEPRECATION -I$(RL) -I$(RL)/external/glfw/include -w
CF=-std=c++20 -O2 $(MIN) -mcpu=apple-m1 -ffast-math -fno-finite-math-only -DGL_SILENCE_DEPRECATION -I$(RL) -Isrc -Wall -Wno-missing-braces -Wno-unused-function -Wno-missing-field-initializers -Wno-missing-designated-field-initializers
FW=$(patsubst %,-framework %,Cocoa IOKit CoreVideo OpenGL CoreAudio AudioToolbox QuartzCore)
RLO=$(patsubst %,build/rl_%.o,rcore rglfw rshapes rtextures rtext rmodels raudio)
OBJ=$(patsubst src/%.cpp,build/%.o,$(wildcard src/*.cpp))
APP=build/RAINRUNNER.app
C=$(APP)/Contents
DEVID ?= Developer ID Application
VER=$(shell plutil -extract CFBundleShortVersionString raw packaging/Info.plist)
DMG=output/RAINRUNNER-$(VER)-mac.dmg
.PHONY: all clean dist
all: $(C)/_CodeSignature/CodeResources
$(C)/_CodeSignature/CodeResources: build/RAINRUNNER build/app.icns packaging/Info.plist $(shell find data -type f)
	rm -rf $(APP)
	mkdir -p $(C)/MacOS $(C)/Resources
	cp build/RAINRUNNER $(C)/MacOS/
	cp packaging/Info.plist $(C)/
	cp build/app.icns $(C)/Resources/
	cp -R data $(C)/Resources/
	cp CREDITS.txt third_party/raylib_LICENSE $(C)/Resources/
	xattr -cr $(APP)
	codesign --force -s - $(APP)
# distribution disk image, signed with Developer ID + hardened runtime (notarization is a separate step, see BUILD.md)
dist: all
	rm -rf build/dmg
	mkdir -p build/dmg output
	ditto $(APP) build/dmg/RAINRUNNER.app
	codesign --force --options runtime --timestamp -s "$(DEVID)" build/dmg/RAINRUNNER.app
	codesign --verify --deep --strict build/dmg/RAINRUNNER.app
	cp あそびかた.txt CREDITS.txt build/dmg/
	ln -s /Applications build/dmg/Applications
	hdiutil create -volname "RAINRUNNER" -srcfolder build/dmg -fs HFS+ -format UDZO -ov $(DMG)
	codesign --force --timestamp -s "$(DEVID)" $(DMG)
build/RAINRUNNER: $(OBJ) $(RLO)
	clang++ $(MIN) -o $@ $^ $(FW)
build/app.icns: data/tex/icon.png
	rm -rf build/app.iconset && mkdir -p build/app.iconset
	for s in 16 32 128 256 512; do sips -z $$s $$s $< --out build/app.iconset/icon_$${s}x$$s.png >/dev/null; d=$$((s*2)); sips -z $$d $$d $< --out build/app.iconset/icon_$${s}x$${s}@2x.png >/dev/null; done
	iconutil -c icns -o $@ build/app.iconset
build/rl_rglfw.o: $(RL)/rglfw.c
	@mkdir -p build
	clang -x objective-c $(RLF) -c $< -o $@
build/rl_%.o: $(RL)/%.c
	@mkdir -p build
	clang $(RLF) -c $< -o $@
build/%.o: src/%.cpp $(wildcard src/*.h)
	@mkdir -p build
	clang++ $(CF) -c $< -o $@
clean:
	rm -rf build
