# architect-feature Specification

## Purpose

The `architect-feature` module is an Eclipse feature (`eclipse-feature` packaging) that groups the Judo Architect branding plugin and declares the required Eclipse platform plugin dependencies needed for the IDE to function. It also bundles Lombok as a Java agent.

## Architecture

- **`feature.xml`** — Feature manifest declaring `hu.blackbelt.judo.eclipse.epp.package.architect.feature` with provider "BlackBelt Technology". References the branding plugin (`hu.blackbelt.judo.eclipse.epp.package.architect`) and declares 30+ required Eclipse platform plugin imports.
- **`lombok.jar`** — Bundled Lombok library injected into the product JVM as `-javaagent:lombok.jar`.
- **`p2.inf`** — P2 provisioning touchpoint instructions for post-install configuration.
- **Helper scripts** — `add-menuitem.sh`, `remove-menuitem.sh` for Linux desktop integration; `fix-lombok.sh` for Lombok agent setup.

### Required Plugin Dependencies

The feature declares `<requires>` imports for these Eclipse plugin categories:

| Category | Plugins |
|----------|---------|
| Core Runtime | `org.eclipse.core.runtime` (3.5.0+) |
| EMF | `org.eclipse.emf.ecore.xmi` (2.10.0+), `org.eclipse.emf.edit.ui` (2.10.0+) |
| P2 Provisioning | `org.eclipse.equinox.p2.operations`, `p2.metadata`, `p2.core`, `p2.repository`, `p2.transport.ecf`, `p2.artifact.repository`, `p2.metadata.repository`, `p2.console`, `p2.engine` |
| UI | `org.eclipse.help`, `org.eclipse.ui.net`, `org.eclipse.ui.workbench.texteditor`, `org.eclipse.ui.ide`, `org.eclipse.ui.ide.application` |
| E4 Workbench | `org.eclipse.e4.ui.workbench`, `e4.ui.model.workbench`, `e4.ui.workbench.addons.swt`, `e4.ui.workbench.renderers.swt`, `e4.ui.workbench.swt` |
| Security | `org.eclipse.equinox.security`, `org.eclipse.equinox.security.ui`, `org.eclipse.jsch.ui` |

## Requirements

### Requirement: Feature Identity

The feature SHALL be identified as `hu.blackbelt.judo.eclipse.epp.package.architect.feature` with provider "BlackBelt Technology".

#### Scenario: Feature is resolvable in p2
- **GIVEN** the feature is installed in an Eclipse distribution
- **WHEN** the p2 provisioning system resolves installed features
- **THEN** the feature SHALL appear with id `hu.blackbelt.judo.eclipse.epp.package.architect.feature` and provider "BlackBelt Technology"

### Requirement: Branding Plugin Inclusion

The feature SHALL include the `hu.blackbelt.judo.eclipse.epp.package.architect` branding plugin.

#### Scenario: Branding plugin is present after feature installation
- **GIVEN** the architect feature is installed
- **WHEN** the Eclipse runtime scans for installed plugins
- **THEN** the `hu.blackbelt.judo.eclipse.epp.package.architect` plugin SHALL be present and active

### Requirement: Platform Plugin Dependencies

The feature SHALL declare all required Eclipse platform plugins as `<requires><import>` entries with minimum version constraints.

#### Scenario: Dependency resolution succeeds
- **GIVEN** the feature is being resolved against an Eclipse SDK target platform
- **WHEN** the p2 resolver checks feature dependencies
- **THEN** all required plugins SHALL be satisfied by the target platform (core.runtime 3.5.0+, EMF 2.10.0+, p2 2.0.0+, E4 workbench 1.10.0+)

### Requirement: Lombok Agent Bundling

The feature SHALL bundle `lombok.jar` for use as a JVM agent in the product distribution.

#### Scenario: Lombok is available for agent injection
- **GIVEN** the feature is built and packaged
- **WHEN** the product assembles the final distribution
- **THEN** `lombok.jar` SHALL be present in the feature directory for use via `-javaagent:lombok.jar`

### Requirement: License Declaration

The feature SHALL reference the `org.eclipse.license` feature for license terms.

#### Scenario: License feature is declared
- **GIVEN** the feature manifest is parsed
- **WHEN** the license-feature attribute is read
- **THEN** it SHALL reference `org.eclipse.license` with version `0.0.0` (any version)
