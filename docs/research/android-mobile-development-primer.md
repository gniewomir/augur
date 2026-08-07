# Android mobile development primer (augur context)

**Scope:** Repo-contextual primer for this project's minimal native Android Hello World scaffold — not a general Android course. Claims about *this* stack are verified against the files listed below; deeper concepts and alternatives cite primary (vendor-owned) docs.

**Date of research:** 2026-08-07

---

## 1. Repo snapshot

This repository is a **native Android** app (Kotlin on the JVM), not Flutter, React Native, or Kotlin Multiplatform. Evidence:

| Choice | What the repo does | File evidence |
| --- | --- | --- |
| Product shape | Single `:app` Android application module | [`settings.gradle.kts`](../../settings.gradle.kts) (`include(":app")`) |
| Language / JVM | Kotlin Android plugin; Java/Kotlin bytecode target **17** | [`app/build.gradle.kts`](../../app/build.gradle.kts) (`jvmTarget = "17"`, `JavaVersion.VERSION_17`); [`build.gradle.kts`](../../build.gradle.kts) Kotlin `2.0.21` |
| UI toolkit | **XML Views** inflated in `onCreate`; **not** Jetpack Compose | [`MainActivity.kt`](../../app/src/main/java/com/example/helloworld/MainActivity.kt), [`activity_main.xml`](../../app/src/main/res/layout/activity_main.xml) |
| Activity base | `AppCompatActivity` | `MainActivity.kt` |
| Package / applicationId | `com.example.helloworld` | `app/build.gradle.kts`, `AndroidManifest.xml` |
| Build tooling | **Gradle 8.9**, **AGP 8.7.3**, Kotlin Android plugin **2.0.21** | [`gradle-wrapper.properties`](../../gradle/wrapper/gradle-wrapper.properties), root [`build.gradle.kts`](../../build.gradle.kts) |
| SDK levels | `minSdk = 24`, `compileSdk = 35`, `targetSdk = 35` | `app/build.gradle.kts` |
| Dependencies | `androidx.core:core-ktx:1.15.0`, `androidx.appcompat:appcompat:1.7.0`, `com.google.android.material:material:1.12.0`, `androidx.constraintlayout:constraintlayout:2.2.0` | `app/build.gradle.kts` |
| Theme | `Theme.MaterialComponents.DayNight.DarkActionBar` (MDC Views / Material Components) | [`themes.xml`](../../app/src/main/res/values/themes.xml) |
| AndroidX | Enabled | [`gradle.properties`](../../gradle.properties) (`android.useAndroidX=true`) |
| R class | Non-transitive R classes | `gradle.properties` (`android.nonTransitiveRClass=true`) |
| Emulator helper | Starts AVD `Pixel_6_API_35` with JDK 17 / Android SDK paths | [`scripts/start-emulator.sh`](../../scripts/start-emulator.sh) |
| Explicitly absent | Compose, DI, Navigation, networking, Room, tests, ADRs, multi-module / KMP | No matching deps, source sets, or docs in-tree |

Launcher wiring: `MainActivity` is `android:exported="true"` with `MAIN` / `LAUNCHER` intent filters in [`AndroidManifest.xml`](../../app/src/main/AndroidManifest.xml).

**Version note:** The numbers above are *what this repo pins*. Official docs may recommend newer AGP/Gradle/SDK/library versions over time; treat repo pins as the local ground truth unless you deliberately upgrade.

---

## 2. Core concepts mapped to these choices

### Activity and lifecycle

An [Activity](https://developer.android.com/guide/components/activities/intro-activities) is a focused screen the system manages. The system drives lifecycle callbacks (`onCreate` → `onStart` → `onResume`, and the reverse path through pause/stop/destroy) — see [The activity lifecycle](https://developer.android.com/guide/components/activities/activity-lifecycle).

This app subclasses [`AppCompatActivity`](https://developer.android.com/reference/kotlin/androidx/appcompat/app/AppCompatActivity), which backports Material/AppCompat features onto older API levels. In `onCreate` it calls `setContentView(R.layout.activity_main)`, the standard Views path of loading an XML layout resource ([Activity lifecycle (Views)](https://developer.android.com/topic/libraries/architecture/views/activity-lifecycle-views)).

### Manifest, intents, and exporting

[`AndroidManifest.xml`](https://developer.android.com/guide/topics/manifest/manifest-intro) declares components, theme, icons, and how the system may start them. The launcher activity uses an [intent filter](https://developer.android.com/guide/components/intents-filters) for `MAIN` + `LAUNCHER`.

Because `targetSdk` is 35 (≥ 31), components with intent filters must set [`android:exported`](https://developer.android.com/guide/topics/manifest/activity-element) explicitly — required since Android 12 behavior changes ([Safer component exporting](https://developer.android.com/about/versions/12/behavior-changes-12#exported)). This repo correctly sets `exported="true"` on the launcher activity.

### Resources and the `R` class

Layouts, strings, themes, and drawables live under `res/`. The build generates an `R` class of integer IDs; code uses `R.layout…` / `R.string…`, XML uses `@layout/…` / `@string/…` ([App resources overview](https://developer.android.com/guide/topics/resources/providing-resources)).

`android.nonTransitiveRClass=true` means each module’s `R` only lists *its own* resources (default behavior for AGP 8.0+; helpful for multi-module apps) — [Optimize your build speed](https://developer.android.com/build/optimize-your-build#use-non-transitive-r-classes), [AGP 8.0 release notes](https://developer.android.com/build/releases/agp-8-0-0-release-notes).

### View system (XML layouts)

UI here is the classic [View](https://developer.android.com/reference/android/view/View) hierarchy: XML inflated into a tree of widgets. The root is [`ConstraintLayout`](https://developer.android.com/develop/ui/views/layout/constraint-layout), which positions children with constraints rather than deep nested `LinearLayout`/`RelativeLayout` trees. A centered `TextView` binds copy via `@string/hello_world`.

This is **not** Compose: there is no `@Composable` tree or Compose runtime dependency.

### AndroidX, AppCompat, Material (Views)

- **AndroidX** is the modern Jetpack package namespace that replaced the old Support Library ([Migrate to AndroidX](https://developer.android.com/jetpack/androidx/migrate)). The project enables it via `android.useAndroidX=true`.
- **AppCompat** supplies backward-compatible Activity/theme APIs used by `AppCompatActivity`.
- **Material Components for Android (MDC-Android)** supplies Material theming/widgets for Views. The app theme parent is `Theme.MaterialComponents.DayNight.DarkActionBar` (Material Components / M2-style theme family) — see [MDC-Android getting started](https://github.com/material-components/material-components-android/blob/master/docs/getting-started.md).

**Docs vs repo:** Material’s own getting-started page (as of this research date) states Views-based MDC-Android is in **maintenance mode**, with Google recommending Compose-first Material development going forward. This scaffold still demonstrates the Views + `Theme.MaterialComponents.*` path. Official Material 3 guidance for Compose is at [Material Design 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3); design system overview at [m3.material.io](https://m3.material.io/).

`androidx.core:core-ktx` adds Kotlin-friendly extensions over AndroidX Core ([Kotlin for Android](https://kotlinlang.org/docs/android-overview.html)).

### SDK levels (`minSdk` / `compileSdk` / `targetSdk`)

From [Configure your build](https://developer.android.com/build):

- **`compileSdk`** — APIs available at compile time (here **35**).
- **`minSdk`** — lowest OS that can install the app (here **24** / Android 7.0).
- **`targetSdk`** — the API level whose *behavior* contract the app opts into (here **35**); independent of but usually kept near `compileSdk`.

Raising `targetSdk` can change runtime behavior (permissions, exported requirements, etc.) even when `minSdk` stays low.

### Gradle and Android Gradle Plugin (AGP)

- **Gradle** orchestrates the build ([Gradle 8.9 release notes](https://docs.gradle.org/8.9/release-notes.html)).
- **AGP** (`com.android.application`) teaches Gradle how to compile Android apps ([About Android Gradle plugin](https://developer.android.com/build/releases/about-agp)).

**Compatibility (official table):** AGP **8.7** requires **minimum Gradle 8.9** — matching this wrapper. [AGP 8.7.0 release notes](https://developer.android.com/build/releases/agp-8-7-0-release-notes) also list **JDK 17** as required to *run* AGP, and max API level **35** for that AGP line — consistent with this project’s JVM 17 settings and `compileSdk`/`targetSdk` 35.

Root `settings.gradle.kts` centralizes repositories (`google()`, `mavenCentral()`) and fails on project-level repos (`FAIL_ON_PROJECT_REPOS`) — standard modern Gradle layout.

### Tooling and emulator

[`scripts/start-emulator.sh`](../../scripts/start-emulator.sh) sets `JAVA_HOME` to OpenJDK 17, `ANDROID_HOME` to the local SDK, and launches the AVD named `Pixel_6_API_35` (or an override argument). AVDs are managed via Android Studio’s Device Manager — [Create and manage virtual devices](https://developer.android.com/studio/run/managing-avds). JDK guidance for AGP 8.x: [Java versions in Android builds](https://developer.android.com/build/jdks).

---

## 3. Mental model of layers not yet present

Google’s [Guide to app architecture](https://developer.android.com/topic/architecture) / [recommendations](https://developer.android.com/topic/architecture/recommendations) describe a layered app this Hello World has not grown into:

```text
┌─────────────────────────────────────────┐
│  UI (Activity / Compose / Fragments)    │  ← this repo: one Activity + XML
├─────────────────────────────────────────┤
│  Presentation (ViewModel, UI state)     │  ← absent
├─────────────────────────────────────────┤
│  Domain (optional use cases)            │  ← absent
├─────────────────────────────────────────┤
│  Data (repositories, Room, network)     │  ← absent
└─────────────────────────────────────────┘
        ↑ DI (Hilt/etc.), Navigation, tests also absent
```

Useful framing while the codebase stays minimal:

| Layer / concern | Role | Status here |
| --- | --- | --- |
| Framework entry | Activity/Manifest | Present (single screen) |
| Presentation state | Survive config changes; expose UI state | Not present |
| Navigation | Multi-screen graph / back stack | Single activity only |
| Dependency injection | Construct graphs; replace fakes in tests | Manual / none |
| Local persistence | Room / DataStore / files | None |
| Networking | OkHttp / Retrofit / etc. | None |
| Automated tests | Local (`test/`) + instrumented (`androidTest/`) | None |

---

## 4. Primary-source reading list

Prioritize these when deepening understanding of *this* stack:

1. [Introduction to activities](https://developer.android.com/guide/components/activities/intro-activities) + [Activity lifecycle](https://developer.android.com/guide/components/activities/activity-lifecycle)
2. [App resources overview](https://developer.android.com/guide/topics/resources/providing-resources)
3. [Build a UI with ConstraintLayout](https://developer.android.com/develop/ui/views/layout/constraint-layout)
4. [Intents and intent filters](https://developer.android.com/guide/components/intents-filters) + [Android 12 exported requirement](https://developer.android.com/about/versions/12/behavior-changes-12#exported)
5. [Configure your build](https://developer.android.com/build) (`minSdk` / `compileSdk` / `targetSdk`)
6. [About Android Gradle plugin](https://developer.android.com/build/releases/about-agp) + [AGP 8.7 release notes](https://developer.android.com/build/releases/agp-8-7-0-release-notes)
7. [Migrate to AndroidX](https://developer.android.com/jetpack/androidx/migrate) + [AndroidX versions](https://developer.android.com/jetpack/androidx/versions)
8. [MDC-Android getting started](https://github.com/material-components/material-components-android/blob/master/docs/getting-started.md) (Views Material; note maintenance-mode banner)
9. [Kotlin for Android](https://kotlinlang.org/docs/android-overview.html)
10. [Create and manage virtual devices](https://developer.android.com/studio/run/managing-avds) + [Java versions in Android builds](https://developer.android.com/build/jdks)
11. [Guide to app architecture](https://developer.android.com/topic/architecture) (where this scaffold would grow next)

---

## 5. Alternate options not in this repo

Options below are **not** demonstrated here. Each includes a brief when-to-consider cue and a primary source.

### Product shape / platforms

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Jetpack Compose (native UI)** | New Android UI; Google’s recommended modern toolkit; Views MDC is in maintenance mode | [Compose documentation](https://developer.android.com/compose), [Compose-first UI](https://developer.android.com/develop/ui/compose/first), [Migrate XML Views → Compose](https://developer.android.com/develop/ui/compose/migrate/migrate-xml-views-to-jetpack-compose) |
| **Kotlin Multiplatform (KMP)** | Share business logic (and optionally UI via Compose Multiplatform) with iOS/other targets while staying in Kotlin | [Kotlin Multiplatform on Android Developers](https://developer.android.com/kotlin/multiplatform), [kotlinlang.org KMP](https://kotlinlang.org/docs/multiplatform/) |
| **Flutter** | One Dart codebase for iOS + Android (and beyond) with its own UI framework | [Flutter on mobile](https://flutter.dev/multi-platform/mobile), [Flutter docs](https://docs.flutter.dev/) |
| **React Native** | JS/React team shipping mobile with native components | [React Native getting started](https://reactnative.dev/docs/getting-started) |
| **Native vs cross-platform tradeoffs** | Choosing among KMP / Flutter / RN / fully native | [Native and cross-platform (JetBrains)](https://kotlinlang.org/docs/multiplatform/native-and-cross-platform.html) |

### UI & navigation

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Material 3 themes (Views or Compose)** | Brand-aligned Material 3; Compose Material3 for new UI | [Material 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3), [m3.material.io](https://m3.material.io/), MDC theming notes for Views |
| **Jetpack Navigation** | Multiple screens / deep links / predictable back stack | [Navigation](https://developer.android.com/guide/navigation) |
| **View Binding** | Type-safe view references instead of `findViewById` (still Views) | [View binding](https://developer.android.com/topic/libraries/view-binding) |
| **Fragments** | Multi-pane / modular screens inside an activity (or Navigation hosts) | [Fragments](https://developer.android.com/guide/fragments) |

### Architecture & DI

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Recommended layered architecture + ViewModel** | Any non-toy app needing testable state and separation from framework entry points | [Architecture recommendations](https://developer.android.com/topic/architecture/recommendations), [ViewModel overview](https://developer.android.com/topic/libraries/architecture/viewmodel) |
| **Hilt** | Standard DI on Android (Dagger-based); recommended by Google for most apps | [Dependency injection with Hilt](https://developer.android.com/training/dependency-injection/hilt-android) |

### Data & I/O

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Room** | Structured local SQLite with compile-time query checks | [Save data with Room](https://developer.android.com/training/data-storage/room) |
| **DataStore** | Preferences / proto key-value (modern SharedPreferences successor) | [DataStore](https://developer.android.com/topic/libraries/architecture/datastore) |
| **OkHttp** | Efficient HTTP client (often underneath higher-level APIs) | [OkHttp overview](https://square.github.io/okhttp/) |
| **Retrofit** | Declare HTTP APIs as Kotlin/Java interfaces on top of OkHttp | [Retrofit](https://square.github.io/retrofit/) |

### Build & modules

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Multi-module Gradle** | Feature isolation, faster incremental builds, clearer boundaries | [Configure your build](https://developer.android.com/build), [Optimize build speed](https://developer.android.com/build/optimize-your-build) |
| **Newer AGP / Gradle** | Access to new build features / Studio support (upgrade deliberately) | [About AGP](https://developer.android.com/build/releases/about-agp) — *this repo uses AGP 8.7.3 + Gradle 8.9; newer lines exist* |

### Testing

| Option | When to consider | Primary source |
| --- | --- | --- |
| **Fundamentals of testing** | Any growth past Hello World | [Fundamentals of testing Android apps](https://developer.android.com/training/testing/fundamentals) |
| **Local unit tests + instrumented UI tests** | Logic vs on-device UI | [What to test](https://developer.android.com/training/testing/fundamentals/what-to-test), [Automate UI tests](https://developer.android.com/training/testing/ui-tests) |
| **Gradle Managed Devices** | CI-friendly emulator farms defined in Gradle | [Gradle Managed Devices](https://developer.android.com/studio/test/gradle-managed-devices) |

---

## Closing

This repo demonstrates the **smallest coherent native Android path**: one Kotlin `AppCompatActivity`, one XML `ConstraintLayout` screen, AndroidX + Material Components (Views), and a Gradle/AGP 8.7 / JDK 17 toolchain aimed at API 24–35. Everything listed in §5 is deliberately out of scope for the scaffold but is the usual next vocabulary when the product grows — start with architecture + tests, then Navigation/DI/data as features demand them.
