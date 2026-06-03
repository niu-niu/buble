PROJECT_NAME = Buble

.PHONY: project open build clean

project:
	xcodegen generate

open: project
	open $(PROJECT_NAME).xcodeproj

build: project
	xcodebuild -project $(PROJECT_NAME).xcodeproj \
		-target $(PROJECT_NAME) \
		-sdk iphonesimulator \
		-configuration Debug \
		-derivedDataPath build

clean:
	rm -rf $(PROJECT_NAME).xcodeproj build
