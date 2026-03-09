# architect-plugin Specification

## Purpose

The `architect` module is an Eclipse branding plugin (`eclipse-plugin` packaging) that defines the "Judo Architect" product identity, including splash screen, icons, about dialog content, default preferences, and the product extension point registration.

## Architecture

The plugin is structured around Eclipse's extension point mechanism:

- **`plugin.xml`** — Registers `hu.blackbelt.judo.eclipse.epp.package.architect.product` as an `org.eclipse.core.runtime.products` extension, using `org.eclipse.ui.ide.workbench` as the base application. Also registers a perspective extension adding the launch action set to the Java perspective.
- **`plugin_customization.ini`** — Defines default preference overrides for the IDE (editor settings, perspective defaults, etc.)
- **`about.mappings`** — Build-time variable substitution file processed by `maven-resources-plugin` during `prepare-package` phase, injecting build version and timestamp into the About dialog.
- **Branding assets** — `splash.bmp` (splash screen), `intro-judo.png` (welcome page branding image), and launcher icons referenced by the product definition.

## Requirements

### Requirement: Product Extension Point Registration

The plugin SHALL register an Eclipse product via the `org.eclipse.core.runtime.products` extension point with `id="product"` and application `org.eclipse.ui.ide.workbench`.

#### Scenario: Product identity is available at runtime
- **GIVEN** the Judo Architect IDE is launched
- **WHEN** the Eclipse runtime resolves the product definition
- **THEN** the product name SHALL be "Judo Architect" and the appName property SHALL be "Judo Architect"

### Requirement: Splash Screen Configuration

The plugin SHALL provide splash screen configuration including startup progress bar and message display areas.

#### Scenario: Splash screen renders during startup
- **GIVEN** the product definition specifies `startupProgressRect="2,290,448,10"` and `startupMessageRect="7,265,320,20"`
- **WHEN** the IDE launches
- **THEN** the splash screen SHALL display with progress bar at coordinates (2,290) with size 448x10 and message area at (7,265) with size 320x20

### Requirement: About Dialog Branding

The plugin SHALL display build-specific information in the About dialog via `about.mappings` variable substitution.

#### Scenario: About dialog shows build metadata
- **GIVEN** the `about.mappings` file is processed during the `prepare-package` Maven phase
- **WHEN** a user opens Help > About in the IDE
- **THEN** the About dialog SHALL display the substituted build version and timestamp

### Requirement: Default Preferences

The plugin SHALL provide default IDE preferences via `plugin_customization.ini`.

#### Scenario: Preferences are applied on fresh workspace
- **GIVEN** a new workspace is created
- **WHEN** the IDE starts with the Judo Architect product
- **THEN** the preferences defined in `plugin_customization.ini` SHALL be applied as defaults

### Requirement: Java Perspective Extension

The plugin SHALL add the debug/launch action set to the Java perspective.

#### Scenario: Launch actions available in Java perspective
- **GIVEN** the user opens the Java perspective
- **WHEN** the perspective is activated
- **THEN** the `org.eclipse.debug.ui.launchActionSet` SHALL be available in the perspective toolbar and menus
