# Development Version and Branch Handling

This document describes the branching strategy, version numbering, and CI/CD pipeline for the judo-epp-architect project. The project uses a GitFlow-based workflow with GitHub Actions for automated builds, releases, and pull request management.

## Branches

The project follows a [GitFlow branching model](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow) with five branch types, each serving a specific purpose in the development lifecycle:

| Branch Pattern | Purpose | Based On |
|---|---|---|
| `develop` | Main development branch with the latest sources of the active version | — |
| `feature/JNG-NUMBER_short_summary` | New feature development for inclusion in the next release | `develop` |
| `(release/)X.Y.Z` | Stabilization branch for a specific release candidate | `develop` |
| `bugfix/JNG-NUMBER_short_summary` | Bug fixes during release candidate testing | release branches |
| `support/JNG-NUMBER_short_summary` | Minor changes to a previous release | release branches |
| `master` | Contains the latest released (stable) sources | merged from release |
| `hotfix/JNG-NUMBER_short_summary` | Critical fixes applied to both release and master | `master` |

> **Note:** The `release/` prefix is reserved for CI use. Bugfix and support branches must be applied to release and development branches of newer versions as well.

### Branch Flow Diagram

```mermaid
gitGraph
    commit id: "initial"
    branch develop order: 1
    commit id: "dev-1"
    branch feature/JNG-1 order: 2
    commit id: "feat-1a"
    commit id: "feat-1b"
    checkout develop
    branch feature/JNG-2 order: 3
    commit id: "feat-2a"
    checkout develop
    merge feature/JNG-2 id: "merge-feat-2"
    merge feature/JNG-1 id: "merge-feat-1"
    branch feature/JNG-3 order: 4
    commit id: "feat-3a"
    checkout develop
    merge feature/JNG-3 id: "merge-feat-3"
    branch release/1.0-beta1 order: 5
    commit id: "rc-1"
    branch bugfix/JNG-4 order: 6
    commit id: "fix-4"
    checkout release/1.0-beta1
    merge bugfix/JNG-4 id: "merge-fix-4"
    checkout develop
    merge release/1.0-beta1 id: "merge-release"
    checkout master
    merge release/1.0-beta1 id: "release-1.0"
```

## Version Numbers

Version numbers follow [semantic versioning](https://semver.org/) with these rules:

| Situation | Version Action |
|---|---|
| Starting a `feature/` branch | Do **not** change the version number |
| Starting a `release/` branch | Increment the **2nd** (minor) number on `develop` |
| Working on a `bugfix/` branch | Do **not** change the version (applied during pre-release testing) |
| Starting a `support/` branch | Increment the **3rd** (patch) number |
| Starting a `hotfix/` branch | Increment the **4th** (build) number |

## GitHub Actions CI/CD Workflows

The CI/CD pipeline consists of several interconnected GitHub Actions workflows. Each workflow triggers under specific conditions and may chain into subsequent workflows.

### build.yml — Main Build Pipeline

This is the primary workflow that runs on every push to `develop` or pull request targeting `develop`, `master`, `increment/*`, or `release/*`.

```mermaid
flowchart TD
    A["Push on develop OR<br/>PR on develop/master/increment/release"] --> B{Branch type?}
    B -->|"master, release/*"| C["Set version from pom.xml<br/>(without -SNAPSHOT)"]
    B -->|"develop, increment/*"| D["Set version as<br/>major.minor.qualifier.date_commitId_branch"]
    C --> E["Build and deploy to Nexus"]
    D --> E
    E --> F["Create git tag v&lt;version&gt;"]
    F --> G{Branch type?}
    G -->|"increment/*, release/*"| H["Create tag merge-pr/&lt;version&gt;"]
    H --> I["Trigger merge-pr-tagged.yml"]
    G -->|develop| J["Build changelog"]
    J --> K["Create GitHub pre-release<br/>with changelog"]
```

### merge-pr-tagged.yml — Pull Request Merge Handler

Triggered when a `merge-pr/*` tag is pushed. It determines whether to merge to `master` (for release versions) or squash to `develop` (for development versions).

```mermaid
flowchart TD
    A["Push on merge-pr/* tag"] --> B["Extract version from tag"]
    B --> C{Version format?}
    C -->|"major.minor.qualifier"| D["Merge PR to master"]
    D --> E["Trigger create-release-on-master.yml"]
    C -->|"other"| F["Squash PR to develop"]
    F --> G["Trigger build.yml"]
    H["Delete merge-pr/&lt;version&gt; tag"] --> I["Done"]
    E --> H
    G --> H
```

### create-release-on-master.yml — Release Publisher

Triggered when code is pushed to `master`. It creates the official GitHub release with a changelog.

```mermaid
flowchart LR
    A["Push on master"] --> B["Get version from tag"]
    B --> C["Build changelog"]
    C --> D["Create GitHub release<br/>(latest) with changelog"]
```

### release.yml — Release Initiator

Manually triggered workflow that initiates a new release. It accepts a version parameter (`auto` or a specific `major.minor.qualifier`).

```mermaid
flowchart TD
    A["Manual trigger with version"] --> B{Version?}
    B -->|"'auto'"| C["Read version from pom.xml<br/>(without -SNAPSHOT)"]
    B -->|"specific"| D["Use given version"]
    C --> E["Set release version"]
    D --> E
    E --> F["Set next version<br/>(qualifier + 1)"]
    F --> G["Create PR on master<br/>with release version"]
    F --> H["Create PR on develop<br/>with next version"]
    G --> I["Trigger build.yml"]
    H --> J["Trigger build.yml"]
```

### Other Workflows

| Workflow | Purpose |
|---|---|
| `bump-version.yml` | Automates version bumping across modules |
| `build-dependabot.yml` | Handles Dependabot-triggered builds |
| `create-release-tagged.yml` | Creates releases from specific tags |
| `delete-old-draft-releases.yml` | Cleans up stale draft releases |
| `jira-description-to-pr.yml` | Copies JIRA ticket description into PR body |
| `sync-labels.yml` | Synchronizes GitHub labels across the repository |

## How to Develop

For issue tracking, the project uses [JIRA](https://blackbelt.atlassian.net/jira/dashboards).

> **Important:** There is no commit without a ticket number. Every pull request and commit message must include a `JNG-xxx` ticket reference.

### Development Workflow

1. Pick up or create a JIRA ticket (e.g., `JNG-1234`)
2. Create a feature branch from `develop`: `feature/JNG-1234_short_description`
3. Develop and commit with ticket references in messages
4. Open a pull request targeting `develop`
5. CI builds and validates the PR automatically
6. After review and approval, the PR is merged (squash or merge depending on branch type)
