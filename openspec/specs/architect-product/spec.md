# architect-product Specification

## Purpose

The `architect-product` module is an Eclipse repository (`eclipse-repository` packaging) that defines the complete Judo Architect IDE product. It assembles 150+ Eclipse features into a distributable product, materializes platform-specific archives, and optionally builds native installers (DEB, RPM, NSIS).

## Architecture

- **`.product` file** (`hu.blackbelt.judo.eclipse.epp.package.architect.product`) — Defines the product identity, included features, JVM arguments, launcher configuration, and platform-specific settings. Uses `org.eclipse.ui.ide.workbench` as the base application.
- **`pom.xml`** — Configures Tycho p2 repository plugin, p2 director for product materialization, `fix-info-plist-maven-plugin` for macOS, and profiles for native installer generation.
- **`icons/`** — Platform-specific launcher icons (`.xpm` for Linux, `.icns` for macOS, `.ico` for Windows).
- **`install.nsi`** — NSIS script template for Windows installer.
- **`p2.inf`** — P2 touchpoint instructions for post-install product configuration.

### Product Assembly Pipeline

```
tycho-p2-repository-plugin (package) → tycho-p2-director materialize-products (package) → fix-info-plist (package) → tycho-p2-director archive-products (verify) → [optional: NSIS/DEB/RPM (verify)]
```

### Key JVM Configuration

| Setting | Value |
|---------|-------|
| Required Java | 21 |
| Min Heap (`-Xms`) | 512m |
| Max Heap (`-Xmx`) | 2048m |
| GC | G1GC with StringDeduplication |
| Java Modules | `--add-modules=ALL-SYSTEM` |
| Default Workspace | `~/judo-architect-workspace` |
| Lombok Agent | `-javaagent:lombok.jar` (Linux/Windows), `-javaagent:../Eclipse/lombok.jar` (macOS) |

## Requirements

### Requirement: Product Identity

The product SHALL be identified as `hu.blackbelt.judo.eclipse.epp.package.architect.product` with display name "Judo Architect" and launcher name `judo-architect`.

#### Scenario: Product launches with correct identity
- **GIVEN** the materialized product is started
- **WHEN** the Eclipse runtime initializes
- **THEN** the product SHALL identify as `hu.blackbelt.judo.eclipse.epp.package.architect.product` with the `-product` program argument

### Requirement: Feature Assembly

The product SHALL include all required Eclipse features covering the full technology stack (Eclipse SDK, EMF, Sirius, Xtext, JDT, PDE, Git, PlantUML, Data Tools, Terminal, UML2, XSD, and the project's own architect feature).

#### Scenario: All features are resolved during materialization
- **GIVEN** the p2 director runs `materialize-products`
- **WHEN** the product definition is resolved against configured p2 repositories
- **THEN** all 150+ declared features SHALL be successfully resolved and installed into the product directory

### Requirement: Bundled JRE

The product SHALL include a stripped JustJ OpenJDK HotSpot JRE 21 via the `org.eclipse.justj.openjdk.hotspot.jre.full.stripped` feature.

#### Scenario: Product runs without external JRE
- **GIVEN** the product archive is extracted on a machine without Java installed
- **WHEN** the user launches `judo-architect`
- **THEN** the product SHALL start using its bundled JRE

### Requirement: Multi-Platform Archive Generation

The product SHALL produce platform-specific archives: `tar.gz` for Linux and macOS, `zip` for Windows.

#### Scenario: Platform archives are created
- **GIVEN** the build runs on a CI agent with the `target-ci` profile
- **WHEN** the `archive-products` goal executes during the `verify` phase
- **THEN** archives SHALL be created as `judo-architect_<version>-<platform>.tar.gz` (or `.zip` for Windows)

### Requirement: macOS App Bundle

The product SHALL produce a macOS application bundle named `JudoArchitect.app` with correct `Info.plist` settings.

#### Scenario: macOS Info.plist is patched
- **GIVEN** the `fix-info-plist-maven-plugin` runs during the `package` phase
- **WHEN** the Info.plist is processed for `JudoArchitect.app`
- **THEN** `NSAppTransportSecurity` SHALL allow arbitrary loads and `NSRequiresAquaSystemAppearance` SHALL be set to true

### Requirement: Windows Installer (Optional)

When the `build-windows-installer` profile is active, the product SHALL produce an NSIS-based Windows installer.

#### Scenario: NSIS installer is generated
- **GIVEN** the `build-windows-installer` profile is active and `makensis` is available
- **WHEN** the `maven-antrun-plugin` executes during the `verify` phase
- **THEN** an NSIS installer SHALL be created with application name "Judo Architect", publisher "BlackBelt Technology", and LZMA compression

### Requirement: Debian Package (Optional)

When the `build-deb-installer-x86_64` or `build-deb-installer-aarch64` profile is active, the product SHALL produce a `.deb` package.

#### Scenario: DEB package is generated for x86_64
- **GIVEN** the `build-deb-installer-x86_64` profile is active
- **WHEN** the `jdeb` plugin executes during the `verify` phase
- **THEN** a `.deb` package SHALL be created installing to `/usr/lib/judo-architect`

### Requirement: RPM Package (Optional)

When the `build-rpm-installer` profile is active, the product SHALL produce an `.rpm` package.

#### Scenario: RPM package is generated
- **GIVEN** the `build-rpm-installer` profile is active
- **WHEN** the `rpm-maven-plugin` executes during the `verify` phase
- **THEN** an RPM package SHALL be created with architecture `x86_64`, group "Software/Development", and installation directory `/usr/lib/judo-architect`

### Requirement: JVM Arguments

The product SHALL configure appropriate JVM arguments for all platforms.

#### Scenario: JVM starts with correct configuration
- **GIVEN** the product is launched
- **WHEN** the JVM initializes with the product's `.ini` file
- **THEN** the JVM SHALL start with `-Xms512m -Xmx2048m -XX:+UseG1GC -XX:+UseStringDeduplication --add-modules=ALL-SYSTEM -Dosgi.requiredJavaVersion=21`
