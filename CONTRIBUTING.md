# Contributing to judo-epp-architect

Thank you for your interest in contributing to the Judo Architect Eclipse Packaging Project. This guide covers how to set up your development environment, understand the project structure, and submit changes.

## Prerequisites

### Java

The project requires **Java 21** (JDK). The build is configured with `maven.compiler.source=21` and `maven.compiler.target=21` in the root `pom.xml`.

To verify your installation:

```sh
java -version
```

Expected output (example):

```
openjdk version "21.0.x" ...
```

### Maven

The project requires **Maven 3.9.4+** (the root `pom.xml` declares `3.9.9` as the reference version).

To verify:

```sh
mvn -version
```

Expected output (example):

```
Apache Maven 3.9.9 ...
```

## Project Structure

This is an Eclipse Tycho-based project that produces a custom Eclipse IDE distribution called **Judo Architect**. It consists of three modules:

| Module | Packaging | Purpose |
|---|---|---|
| `architect/` | `eclipse-plugin` | Branding plugin containing splash screen, icons, product metadata, and custom preferences |
| `architect-feature/` | `eclipse-feature` | Eclipse feature definition that bundles the branding plugin and declares required platform dependencies |
| `architect-product/` | `eclipse-repository` | Product definition that assembles the full IDE distribution with all features, produces platform-specific archives (tar.gz, zip, deb, rpm) |

```mermaid
graph TD
    A[architect-product<br/>eclipse-repository] --> B[architect-feature<br/>eclipse-feature]
    B --> C[architect<br/>eclipse-plugin]
    A --> D[Eclipse SDK Features]
    A --> E[EMF / Sirius / Xtext]
    A --> F[JDT / PDE / Git]
    A --> G[Judo EPP Commons]
    A --> H[Epsilon Runtime]
```

## Submission Guidelines

### Submitting an Issue

Before opening a new issue, search the [issue tracker](https://github.com/BlackBeltTechnology/judo-epp-architect/issues) to check if the problem has already been reported or discussed.

When filing a bug report, include:

- Output of `java -version` and `mvn -version`
- The `pom.xml` or `.flattened-pom.xml` (when applicable)
- A minimal reproduction scenario that demonstrates the failure

A minimal reproduction helps maintainers quickly confirm the bug and verify the fix. File new issues using the [issue form](https://github.com/BlackBeltTechnology/judo-epp-architect/issues/new/choose).

### Submitting a Pull Request

This project follows [GitHub's standard forking model](https://guides.github.com/activities/forking/). Fork the project and submit pull requests from your fork.

> **Important:** Every commit must reference a JIRA ticket (`JNG-xxx`). See the [CI Flow documentation](.github/CIFLOW.md) for details on how branches, versions, and CI pipelines work.

## Build Commands

### Run Tests

```sh
mvn clean test
```

### Run Full Build

```sh
mvn clean install
```

### Build with Specific Platform Profiles

The build uses OS-specific Maven profiles that activate automatically based on your platform:

| Profile | Activates On |
|---|---|
| `mac-aarch64` | macOS ARM64 (Apple Silicon) |
| `mac-x86_64` | macOS x86_64 (Intel) |
| `linux-aarch64` | Linux ARM64 |
| `linux-x86_64` | Linux x86_64 |
| `windows` | Windows x86_64 |

### Build Platform Installers

```sh
# Windows NSIS installer
mvn clean verify -Pbuild-windows-installer

# Debian package (x86_64)
mvn clean verify -Pbuild-deb-installer-x86_64

# Debian package (aarch64)
mvn clean verify -Pbuild-deb-installer-aarch64

# RPM package
mvn clean verify -Pbuild-rpm-installer
```

## Key Maven Profiles

| Profile | Purpose |
|---|---|
| `modules` | Activates the three sub-modules (default: active) |
| `sign-artifacts` | Signs build artifacts with GPG |
| `release-dummy` | Dummy distribution management for local testing |
| `release-judong` | Deploys to the JUDO NG Nexus repository |
| `release-central` | Deploys to Maven Central |
| `release-p2-judong` | Deploys the p2 update site to JUDO NG Nexus |
| `target-ci` | CI-specific target platform configuration |
| `generate-github-asciidoc-diagrams` | Generates PNG diagrams from AsciiDoc PlantUML blocks |
| `update-source-code-license` | Updates license headers across source files |
