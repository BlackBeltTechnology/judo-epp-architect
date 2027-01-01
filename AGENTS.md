# Judo EPP Architect - Project Documentation

## Project Overview


**Repository:** BlackBeltTechnology/judo-epp-architect
**License:** Eclipse Public License 2.0 (EPL-2.0)
**Java Version:** 21
**Build System:** Maven 3.9.9 with Eclipse Tycho 4.0.13

1. **Custom Eclipse IDE Distribution** — This project builds "Judo Architect", a purpose-built Eclipse IDE distribution tailored for JUDO model-driven development. It packages Eclipse SDK with EMF, Sirius, Xtext, and JUDO-specific tooling into a ready-to-use IDE.
2. **Multi-Platform Packaging** — Produces platform-specific archives (tar.gz for Linux/macOS, zip for Windows) and native installers (DEB, RPM, NSIS) for x86_64 and aarch64 architectures.
3. **Eclipse Tycho Build** — Uses Eclipse Tycho to build OSGi bundles, features, and products from a Maven-based build system, pulling dependencies from both Maven Central and Eclipse p2 repositories.
4. **Branding & Customization** — Includes custom splash screen, icons, launcher configuration, JVM arguments (Lombok agent, G1GC, 2GB heap), and default workspace preferences.
5. **CI/CD Pipeline** — GitHub Actions workflows handle building, versioning, releasing, and deploying to Nexus and p2 update sites following a GitFlow branching model.

## Code Instructions

1. First think through the problem, read the codebase for relevant files.
2. Before you make any major changes, check in with me and I will verify the plan.
3. Please every step of the way just give me a high level explanation of what changes you made.
4. Make every task and code change you do as simple as possible. We want to avoid making any massive or complex changes. Every change should impact as little code as possible. Everything is about simplicity.
5. Maintain a documentation file that describes how the architecture of the app works inside and out.
6. Never speculate about code you have not opened. If the user references a specific file, you MUST read the file before answering. Make sure to investigate and read relevant files BEFORE answering questions about the codebase. Never make any claims about code before investigating unless you are certain of the correct answer - give grounded and hallucination-free answers.
7. For implementation use TDD (Test-Driven Development): write or update tests first to define the expected behaviour, verify they fail, then write the minimal implementation to make them pass.
8. Use DRY (Don't Repeat Yourself): extract reusable logic into separate classes, utilities, or components. If the same pattern appears in multiple places, refactor it into a shared helper.

## Directory Structure

```
judo-epp-architect/
├── architect/                  # Eclipse branding plugin (splash, icons, plugin.xml)
├── architect-feature/          # Eclipse feature definition (feature.xml, dependencies)
├── architect-product/          # Product definition and installer packaging
│   ├── hu.blackbelt.judo.eclipse.epp.package.architect.product  # Product config
│   ├── icons/                  # Platform launcher icons
│   ├── install.nsi             # NSIS Windows installer script
│   ├── src/                    # Product source resources
│   └── pom.xml                 # Installer profiles (deb, rpm, nsis)
├── .github/
│   ├── workflows/              # GitHub Actions CI/CD workflows
│   └── CIFLOW.md               # CI pipeline documentation
├── pom.xml                     # Root POM with Tycho configuration
├── logback-test.xml            # Logging configuration for tests
├── CONTRIBUTING.md             # Contributor guide
└── AGENTS.md                   # This file
```

## Core Modules

### Build Layers

| Module | Type | Packaging | Purpose |
|--------|------|-----------|---------|
| `architect/` | Eclipse Plugin | `eclipse-plugin` | Branding plugin with splash screen, product icons, `plugin.xml` defining the product extension point, and `plugin_customization.ini` for default preferences |
| `architect-feature/` | Eclipse Feature | `eclipse-feature` | Feature manifest (`feature.xml`) that groups the branding plugin and declares required Eclipse platform plugin imports (core.runtime, EMF, p2, UI workbench) |
| `architect-product/` | Eclipse Repository | `eclipse-repository` | Product definition assembling 150+ Eclipse features into the final IDE distribution; handles p2 director materialization, archive creation, and native installer packaging |

### Module Dependency Flow

The modules have a strict layered dependency:

```
architect-product → architect-feature → architect
```

The product module pulls in all external Eclipse features (EMF, Sirius, Xtext, JDT, PDE, Git, PlantUML, Data Tools, Terminal, UML2, XSD, etc.) alongside the project's own feature.

## Technology Stack

### Core Technologies

- **Eclipse Tycho 4.0.13** — Maven plugin for building Eclipse/OSGi artifacts
- **Eclipse Platform** — Base IDE framework (RCP, JDT, PDE)
- **Eclipse EMF** — Eclipse Modeling Framework for model-driven development
- **Eclipse Sirius** — Graphical modeling workbench
- **Eclipse Xtext** — DSL development framework
- **Eclipse EGit / JGit** — Git integration
- **Lombok** — Java boilerplate reduction (injected via `-javaagent`)
- **Epsilon Runtime** — Model management and transformation
- **Judo EPP Commons** — Shared JUDO Eclipse packaging components
- **EMF Genmodel Generator / Judo Genmodel Generator** — Code generation from EMF models

### Included Eclipse Features (Key Groups)

| Category | Features |
|----------|----------|
| Platform | Eclipse SDK, RCP, PDE, JDT, Equinox P2 |
| Modeling | EMF SDK, Sirius (runtime + specifier), Ecore Tools, EMF Compare |
| Code Generation | Xtext SDK, EMF Codegen, Xtend, MWE2 |
| Data | Eclipse Data Tools (SQL, PostgreSQL, SQLite, HSQLDB) |
| SCM | EGit, JGit (with SSH, LFS, GPG support), GitFlow |
| UML | UML2 SDK |
| Visualization | PlantUML, GEF, GMF, Draw2D |
| Terminal | TM Terminal (SSH, Telnet, Local) |
| Web | WST (XML, JSON, XSL, Web) |
| Quality | EclEmma (code coverage) |

### Build & Quality

- **Maven 3.9.9** — Build orchestration
- **Surefire 3.5.1** — Test execution
- **JaCoCo 0.8.16** — Code coverage
- **SonarQube** (via sonar-maven-plugin 3.9.1.2184) — Static analysis
- **Logback 1.5.12 / SLF4J 2.0.16** — Logging
- **fix-info-plist-maven-plugin** — macOS Info.plist post-processing
- **jdeb** — Debian package builder
- **rpm-maven-plugin** — RPM package builder
- **NSIS** — Windows installer (via maven-antrun-plugin)

## Build Commands

```sh
# Full build (uses active platform profile automatically)
mvn clean install

# Run tests only
mvn clean test

# Build with specific profile
mvn clean verify -Pmodules

# Build Windows installer
mvn clean verify -Pbuild-windows-installer

# Build Debian package (x86_64)
mvn clean verify -Pbuild-deb-installer-x86_64

# Build RPM package
mvn clean verify -Pbuild-rpm-installer

# Sign artifacts
mvn clean install -Psign-artifacts

# Deploy to JUDO NG Nexus
mvn clean deploy -Prelease-judong

# Deploy p2 site to Nexus
mvn clean deploy -Prelease-p2-judong
```

> **Note:** There is no `mvnw` wrapper. Use system-installed Maven.

### Maven Profiles

| Profile | Purpose |
|---------|---------|
| `modules` | Activates the three sub-modules (default: active by property) |
| `sign-artifacts` | Signs artifacts with GPG via maven-gpg-plugin |
| `release-dummy` | Local/test distribution management endpoint |
| `release-judong` | Deploys to JUDO NG Nexus repository |
| `release-central` | Deploys to Maven Central via Sonatype OSSRH |
| `release-p2-judong` | Deploys p2 update site to JUDO NG Nexus |
| `mac-aarch64` | macOS ARM64 target platform (auto-activates) |
| `mac-x86_64` | macOS x86_64 target platform (auto-activates) |
| `linux-aarch64` | Linux ARM64 target platform (auto-activates) |
| `linux-x86_64` | Linux x86_64 target platform (auto-activates) |
| `windows` | Windows x86_64 target platform (auto-activates) |
| `target-ci` | CI-specific target platform (activated by `ci` property) |
| `generate-github-asciidoc-diagrams` | Generates PNG diagrams from AsciiDoc PlantUML |
| `update-source-code-license` | Updates EPL-2.0 license headers in source files |
| `build-windows-installer` | Creates NSIS-based Windows installer |
| `build-deb-installer-x86_64` | Creates Debian package for x86_64 |
| `build-deb-installer-aarch64` | Creates Debian package for aarch64 |
| `build-rpm-installer` | Creates RPM package for x86_64 |

## Key Configuration Files

| File | Purpose |
|------|---------|
| `pom.xml` | Root POM defining Tycho version, p2 repositories, dependencies, and all build profiles |
| `architect/plugin.xml` | Eclipse product extension point — defines "Judo Architect" as an `org.eclipse.core.runtime.products` product |
| `architect/plugin_customization.ini` | Default IDE preferences (editor settings, perspective, etc.) |
| `architect/about.mappings` | Build-time variable substitution for the About dialog |
| `architect-feature/feature.xml` | Feature manifest listing required Eclipse plugins and the branding plugin |
| `architect-product/hu.blackbelt.judo.eclipse.epp.package.architect.product` | Product definition with all 150+ features, JVM args, launcher config |
| `architect-product/install.nsi` | NSIS script for Windows installer generation |
| `architect-product/p2.inf` | p2 provisioning instructions for the product |
| `logback-test.xml` | Logback configuration for test execution |

## Development Environment

**Required:**
- Java 21 JDK
- Maven 3.9.4+
- Git

**Optional (for installer builds):**
- NSIS (`makensis`) — for Windows installer
- `dpkg-deb` — for Debian packages
- `rpmbuild` — for RPM packages

**IDE Configuration:**
- VS Code settings are provided in `.vscode/settings.json` (Java format disabled, autobuild disabled, Maven source download enabled)
- Zed settings are provided in `.zed/settings.json` (equivalent JDTLS configuration)

**JVM Settings (in product):**
- Minimum heap: 512 MB, Maximum heap: 2048 MB
- GC: G1GC with String Deduplication
- Lombok agent injected via `-javaagent`
- Required Java version: 21
- Default workspace: `~/judo-architect-workspace`

## Git Workflow

- **Main Branch:** `develop`
- **Release Branch:** `master` (contains latest released version)
- **Versioning:** `${revision}` (flatten-maven-plugin), semantic versioning
- **Branching Model:** GitFlow (see [.github/CIFLOW.md](.github/CIFLOW.md))
- **Ticket Requirement:** Every commit must reference a JIRA ticket (`JNG-xxx`)
- **CI/CD:** GitHub Actions (build, release, merge-pr, version bump)

## Important Notes

1. **Every commit must reference a JIRA ticket** (`JNG-xxx`). There is no commit without a ticket number.
2. **This is NOT a library** — it is a product build. There is no source code to compile in the traditional sense; the project assembles an Eclipse distribution from existing plugins and features.
3. **Platform profiles auto-activate** based on OS/architecture. CI uses the `target-ci` profile instead.
4. **P2 repositories** are defined in the root `pom.xml` and include Eclipse platform repos, Epsilon Runtime, Judo EPP Commons, and EMF/Judo Genmodel generators.
5. **Lombok** is bundled in `architect-feature/lombok.jar` and injected as a Java agent in the product's VM arguments.
6. **The product bundles JustJ OpenJDK 21** — the JRE is included in the distribution via the `org.eclipse.justj.openjdk.hotspot.jre.full.stripped` feature.
7. **macOS builds** require special handling: `fix-info-plist-maven-plugin` patches the `Info.plist`, and the app bundle is named `JudoArchitect.app`.

## Related Documentation

- [Contributing Guide](CONTRIBUTING.md) — How to set up the dev environment and submit changes
- [CI Flow Documentation](.github/CIFLOW.md) — Branching, versioning, and CI/CD pipeline details

<!-- dox-doctrine -->
## Documentation Update Protocol (WRITE discipline)

Per-directory `AGENTS.md` files form a tree. Each directory `AGENTS.md` is the
per-file record for the files in that directory. This module-root `AGENTS.md`
holds doctrine + architecture pointers only — never a per-file index.

**Keep the root lean.** This file loads into every agent turn — every byte costs
tokens on every turn. A verbose root file buries the rules the model must follow
(signal dilution) and measurably degrades adherence; a lean file keeps doctrine
salient. Default assumption: your update does NOT belong in the root — route it
by the table below.

**Route every doc update by kind:**

| Kind of update | Goes in |
|---|---|
| New file in a directory, or its per-file detail / change history | Nearest directory `AGENTS.md`. Add a `` | `<basename>` | <purpose> | `` row, path-alphabetical. |
| Data flow, protocol, architecture rationale | `docs/architecture.md` or a `docs/<topic>.md` |
| End-user / developer setup | `README.md` |
| Cross-cutting rule every agent needs every turn (rare) | this module-root `AGENTS.md` |

**Read before editing (chain walk).** Before editing a file, read the nearest
`AGENTS.md` chain root→leaf so you know the file's recorded purpose, contracts,
and change history. Do not edit blind.

**Update after editing (closeout pass).** After changing a file, update its row
in the nearest directory `AGENTS.md`: find the file's row, update its purpose in
place; if absent, add it in path-alphabetical order. New directory → scaffold
its `AGENTS.md`. One row per file. The purpose carries a one-line summary, key
exported symbols, contracts/invariants, and `See change: <id>` history.

**Row style (caveman).** Short declarative fragments. Drop articles. Subject →
verb → object, present tense. One fact per row. Prefer concrete tokens (paths,
symbols, env vars) over prose. Keep identifiers verbatim.

**Size rule — split an over-large directory `AGENTS.md` file-based.** pi
auto-injects a directory `AGENTS.md` on every turn when cwd sits at/below it, so
an over-large directory `AGENTS.md` is not supported. Split it file-based: a row
exceeding the length threshold promotes to a per-file `<File>.AGENTS.md`
sidecar carrying that file's full detail (including every `See change:`). The
sidecar is pull-only — its name is not `AGENTS.md`, so pi never auto-injects it
— yet it stays search-indexed (`agents` doc_type). The directory `AGENTS.md`
keeps a one-line summary plus a `→ see `<File>.AGENTS.md`` pointer. Rows within
the threshold stay verbatim (lossless).

## Finding docs (READ discipline)

`kb_*` tools are faster and cheaper than raw search — they return a one-line
purpose + key exports per file, not raw bytes. **This fires on the ACTION, not
the intent** — before you `grep`/`rg` for a symbol, `cat`/read a file to learn
what it does, or chase an import, the kb call goes first. It fires **even
mid-task when you already know the file**; knowing the file does not exempt you.
When your reflex is the left column, run the right column instead:

| You're about to… | Do this FIRST instead |
|---|---|
| `grep -rn "SymbolName" src/` — find where a fn / type / const lives | `kb_search --doc-type agents "SymbolName"` — tree indexes key exports per file |
| `grep -rn "feature\|topic" src/` — how does X work / where's X handled | `kb_search "feature topic"` |
| `cat` / read a file just to learn its purpose before editing | `kb agents <path>` — one-line purpose + exports + change history |
| chase imports / callers across files | `kb_neighbors <path\|heading>` |
| read one doc section in full | `kb_get <path> <section>` |

**Fall-through (explicit):** if the kb call returns nothing relevant, `rg` /
source read is allowed — then add the missing directory `AGENTS.md` row per the
WRITE discipline. kb does NOT replace grep; it goes first.

<!-- dox-check -->
## Pull request check for `AGENTS.md` rows

Which files need a row: files in a directory that has an `AGENTS.md`. Files in the repository root need none, and files
in an existing directory without an `AGENTS.md` need none until it gets one; never add them to this file. A new source
directory gets its own `AGENTS.md`. Without the `kb_*` tools, search with `rg` and read the files directly.

`.github/workflows/dox.yml` reports on a pull request: a changed file whose row was not updated, a deleted file that still
has a row, and in `src/` also a new file without a row, a new directory without an `AGENTS.md`, and a new row that
names a missing file. It does not ask for changes to `pom.xml` rows. With `--mode warn` in the workflow it only reports, with `--mode fail` it fails the pull request.
Run it before you push: `python3 .github/scripts/check-dox.py --base origin/develop` (`origin/master` in a repository
without `develop`).

Rows still right after the change? End a commit message with an empty line and then this line:
`Dox-Unchanged: <reason>`
It counts for every unchanged row of the pull request, so read them all first.
