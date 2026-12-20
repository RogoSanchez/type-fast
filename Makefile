PUBSPEC_FILE = pubspec.yaml

.PHONY: bump-build build-aab release

bump-build:
	@echo "Incrementando el número de compilación..."
	version_manager --increment build
	@echo "Versión actualizada: $$(grep '^version:' $(PUBSPEC_FILE))"

build-aab:
	@echo "Construyendo App Bundle de Release..."
	UPLOAD_CRASHLYTICS=true flutter build appbundle --release -v 
	@echo "Build completado: build/app/outputs/bundle/release/app-release.aab"

release: bump-build build-aab
	@echo "¡Proceso de release completado!"