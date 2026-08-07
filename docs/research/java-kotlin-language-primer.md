# Java & Kotlin language primer

**Scope:** Language-level primer for developers coming from C-inspired syntax (C, C++, C#, Objective-C, JavaScript, etc.): (1) core Java rules that differ from that family, and (2) how Kotlin intentionally changes and builds on Java / the JVM. Not a full language tutorial. Optional repo note: this project uses Kotlin on the JVM for Android (see [`android-mobile-development-primer.md`](android-mobile-development-primer.md)); the content below stands alone as a language primer.

**Date of research:** 2026-08-07

**Edition anchors:** Java claims cite the [Java Language Specification, Java SE 21](https://docs.oracle.com/javase/specs/jls/se21/html/index.html) / matching Oracle SE docs unless noted. Kotlin claims cite [kotlinlang.org](https://kotlinlang.org/docs/home.html) language guide pages (stable features unless noted).

---

## 1. Java vs C-inspired languages — core differentiating rules

Java’s syntax is related to C/C++, but the language is organized differently: many C/C++ features that create unsafety or platform variance are omitted, and the machine representation is not exposed through the language ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)).

### 1.1 Static typing, bytecode, and the JVM

| Rule | Java fact | Typical C-family contrast |
| --- | --- | --- |
| Typing | Strongly and statically typed; every variable/expression has a compile-time type ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html), [§4](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)) | C/C++ are statically typed but allow more unchecked reinterpretation; JavaScript is dynamically typed |
| Compilation target | Normally compiled to a machine-independent bytecode / `class` file format ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html); [JVMS §1](https://docs.oracle.com/javase/specs/jvms/se21/html/jvms-1.html)) | C/C++ usually compile to native object code; JS is typically interpreted/JIT’d from source |
| Portability model | JVM is an abstract machine; any language that emits a valid `class` file can run on it ([JVMS §1.2](https://docs.oracle.com/javase/specs/jvms/se21/html/jvms-1.html)) | Native toolchains are OS/CPU-specific |

### 1.2 Memory and object model (no manual free; no raw pointers)

- **Automatic storage management:** The language includes automatic storage management, typically a garbage collector — avoiding explicit deallocation (`free` / `delete`) ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)). HotSpot GCs allocate, track live objects, and reclaim unused heap memory ([GC Tuning Guide — What Is a Garbage Collector?](https://docs.oracle.com/en/java/javase/21/gctuning/introduction-garbage-collection-tuning.html)).
- **No unsafe unchecked access:** The language does not include unsafe constructs such as array access without index checking ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)). Array accesses are bounds-checked ([JLS §10](https://docs.oracle.com/javase/specs/jls/se21/html/jls-10.html)).
- **References, not pointer arithmetic:** Values of reference types are references to objects (or `null`); the language does not expose machine addresses or pointer arithmetic ([JLS §4](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)).
- **Objects are heap instances:** An object is a dynamically created class instance or array; many references may point to the same object ([JLS §4](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)).

### 1.3 Two kinds of types: primitives vs references (+ `null`)

| Kind | Holds | Notes |
| --- | --- | --- |
| **Primitive** | Exact primitive value (`boolean`, `byte`, `short`, `int`, `long`, `char`, `float`, `double`) | Fixed sizes on all machines; primitive values do not share state ([JLS §4.2](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)) |
| **Reference** | Reference to a class/interface/array instance, or `null` | Class/interface/array types; all objects support `Object` methods ([JLS §4](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)) |

**`null`:** There is a special null type; the null reference is its only value and may be assigned to any reference type — not to primitives ([JLS §4.1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html); [Primitive Data Types tutorial](https://docs.oracle.com/javase/tutorial/java/nutsandbolts/datatypes.html)). Using a null reference at runtime commonly yields `NullPointerException` ([JLS §11](https://docs.oracle.com/javase/specs/jls/se21/html/jls-11.html)).

**Integral signedness:** `byte`/`short`/`int`/`long` are signed two’s-complement; `char` is the unsigned 16-bit UTF-16 code unit type ([JLS §4.2](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)). There are **no unsigned `int`/`long` primitive types** in the language. Since Java SE 8, `Integer`/`Long` expose unsigned *operations* on the same bit patterns (e.g. `compareUnsigned`, `divideUnsigned`) without adding unsigned primitives ([Integer API](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/Integer.html); [Primitive Data Types tutorial](https://docs.oracle.com/javase/tutorial/java/nutsandbolts/datatypes.html)).

**Arrays:** Arrays are objects (not raw contiguous C arrays); length is fixed after creation; a variable of array type holds a *reference* ([JLS §10](https://docs.oracle.com/javase/specs/jls/se21/html/jls-10.html)). Unlike C, a `char[]` is not a `String` and is not NUL-terminated ([JLS §10.9](https://docs.oracle.com/javase/specs/jls/se21/html/jls-10.html)).

### 1.4 Pass-by-value (including for references)

Everything is passed **by value**:

- Primitives: the method gets a copy of the value; reassigning the parameter does not change the caller’s variable.
- References: the method gets a copy of the *reference*. It can mutate the shared object (if accessible), but reassigning the parameter does not retarget the caller’s variable.

([Passing Information to a Method or a Constructor](https://docs.oracle.com/javase/tutorial/java/javaOO/arguments.html))

This is the usual “Java is pass-by-value, not pass-by-reference” mental model that trips up people who equate “object argument” with C++ reference/`&` or C pointer semantics.

### 1.5 Single class inheritance + interfaces

- Classes support **single inheritance** of classes: each class has one superclass, ultimately `Object` ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)).
- Unrelated classes may **implement** the same interface(s); classes/interfaces support multiple inheritance *from interfaces* ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)).

Contrast: C++ multiple class inheritance; Objective-C protocols are closer in spirit to interfaces than to Java’s single-class rule.

### 1.6 Checked exceptions

Exceptions are non-resuming. Classes of throwable are partitioned into:

- **Unchecked:** `RuntimeException` and subclasses, plus `Error` and subclasses
- **Checked:** all other `Throwable` subclasses

A method/constructor that can result in a checked exception must declare it in `throws` (or handle it); the compiler enforces this ([JLS §11.1–11.2](https://docs.oracle.com/javase/specs/jls/se21/html/jls-11.html)). Most C-family languages either lack exceptions (C) or do not have Java’s checked/`throws` contract (C++, C#, JavaScript).

### 1.7 Packages and visibility

Programs are organized into **packages** (hierarchical names); members may be restricted to the package, module, or further ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)). Member access modifiers:

| Modifier | Class | Package | Subclass (other package) | Everywhere |
| --- | --- | --- | --- | --- |
| `public` | ✓ | ✓ | ✓ | ✓ |
| `protected` | ✓ | ✓ | ✓ | |
| *(package-private / no modifier)* | ✓ | ✓ | | |
| `private` | ✓ | | | |

([Controlling Access to Members of a Class](https://docs.oracle.com/javase/tutorial/java/javaOO/accesscontrol.html))

Default (no modifier) is package-private — a common surprise for C#/`internal` or JS module mental models.

### 1.8 Operators, control flow, and what Java deliberately lacks

- **Fixed operators:** Expressions/operators are defined by the language ([JLS §15](https://docs.oracle.com/javase/specs/jls/se21/html/jls-15.html)). Method/constructor *overloading* exists; there is **no** language mechanism for user-defined operator overloads on types (unlike C++/C#). Java *does* overload methods by signature ([JLS §8](https://docs.oracle.com/javase/specs/jls/se21/html/jls-8.html)).
- **Boolean control flow:** Control-flow conditions require `boolean`/`Boolean`; there is no C-style “nonzero is true” for integers/pointers ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html) summarizing §14).
- **No `goto`:** Labeled `break`/`continue` exist instead ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)).
- **Concurrency in the language:** Threads and monitors (`synchronized`) plus a defined memory model ([JLS §1](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html), Chapter 17).

### 1.9 Quick “gotcha” checklist (C-family → Java)

1. No manual `free`/`delete`; GC reclaims unreachable objects.
2. No pointer arithmetic; references or primitives only.
3. `null` is a first-class reference value; NPEs are runtime.
4. Method args are always copies of values (primitive or reference).
5. One superclass; interfaces for multiple type inheritance.
6. Checked exceptions are part of method contracts.
7. Package-private is the default member visibility.
8. Integral primitives are signed (except `char`); unsigned arithmetic is API-level, not type-level (historically / still for language primitives).
9. Compile to bytecode; run on a JVM — not “compile once to one native binary.”

---

## 2. How Kotlin builds on and changes Java

Kotlin is a statically typed language that **targets the JVM** (also Android, JS, Wasm, Native). On the JVM it produces **Java-compatible bytecode** and is designed for interoperability with existing Java code ([Kotlin FAQ](https://kotlinlang.org/docs/faq.html); [Calling Java from Kotlin](https://kotlinlang.org/docs/java-interop.html)). Frame: Kotlin improves the *language* on top of the same platform/ecosystem; it does not replace the JVM or Java libraries.

*(Version note: FAQ current release at research time was Kotlin **2.4.10** (2026-07-14); features below are from the stable language guide unless marked experimental.)*

### 2.1 Null safety (largest intentional delta)

Java: any reference type may be `null` ([JLS §4](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)).

Kotlin: the type system distinguishes **non-nullable** (`String`) from **nullable** (`String?`). Assigning `null` to a non-nullable type is a compile-time error; calling members on nullables requires `?.`, `!!`, explicit checks, etc. ([Null safety](https://kotlinlang.org/docs/null-safety.html)).

**Java interop seam:** Java types appear as **platform types** (`T!` in tooling): null-checks are relaxed like Java; you choose nullable vs non-null when you annotate/assign ([Calling Java from Kotlin — Null-safety and platform types](https://kotlinlang.org/docs/java-interop.html)). Nullability annotations on Java APIs map to real Kotlin nullability.

### 2.2 Concise OO surface: properties, data classes, defaults

| Feature | What Kotlin adds | Primary doc |
| --- | --- | --- |
| **Properties** | `val`/`var` with auto getters/setters (custom accessors allowed); JavaBeans-style Java getters/setters appear as synthetic properties from Kotlin | [Properties](https://kotlinlang.org/docs/properties.html), [Java interop — getters/setters](https://kotlinlang.org/docs/java-interop.html) |
| **Primary constructors** | Class header can declare constructor params and properties in one place | [Classes](https://kotlinlang.org/docs/classes.html) |
| **Data classes** | `data class` generates `equals`/`hashCode`/`toString`/`copy`/`componentN` from primary-constructor properties | [Data classes](https://kotlinlang.org/docs/data-classes.html) |
| **Default & named args** | Optional parameters reduce overload explosion; call sites may name arguments | [Functions](https://kotlinlang.org/docs/functions.html) |

### 2.3 Smart casts, `when`, sealed hierarchies

- **Smart casts:** After an `is` check (or equivalent control-flow proof), the compiler inserts a safe cast for immutable-enough bindings ([Type checks and casts](https://kotlinlang.org/docs/typecasts.html)).
- **`when`:** Analogous to `switch`, but usable as expression or statement; supports type checks, ranges, multiple labels; as an expression must be exhaustive ([Conditions and loops](https://kotlinlang.org/docs/control-flow.html)).
- **Sealed classes/interfaces:** Closed hierarchies known at compile time; pair with exhaustive `when` without `else` ([Sealed classes](https://kotlinlang.org/docs/sealed-classes.html)).

### 2.4 Extensions and operator conventions

- **Extension functions/properties:** Add call-site APIs to existing types without inheritance or modifying the type; resolved **statically** (not virtual on the extension receiver) ([Extensions](https://kotlinlang.org/docs/extensions.html)).
- **Operator overloading:** A fixed set of operators maps to `operator` functions (`plus`, `get`, `compareTo`, …) ([Operator overloading](https://kotlinlang.org/docs/operator-overloading.html)) — intentional contrast with Java’s fixed operator set.

### 2.5 Inheritance and visibility deltas

- Still **single class inheritance**; interfaces for additional contracts. Default superclass is `Any` (not Java’s `Object` name, but interoperable on JVM) ([Inheritance](https://kotlinlang.org/docs/inheritance.html)).
- Classes and members are **`final` by default**; mark `open` to allow subclassing/overrides ([Inheritance](https://kotlinlang.org/docs/inheritance.html)).
- Visibility: `public` (default), `private`, `protected`, plus **`internal`** (module-wide) ([Visibility modifiers](https://kotlinlang.org/docs/visibility-modifiers.html)). Top-level functions/properties in a file are first-class (no mandatory class wrapper).

### 2.6 Exceptions: all unchecked from Kotlin’s POV

“Kotlin does not have checked exceptions” ([Comparison to Java](https://kotlinlang.org/docs/comparison-to-java.html)). Kotlin treats exceptions as unchecked by default: you may catch them, but you need not declare them ([Exceptions](https://kotlinlang.org/docs/exceptions.html)). Java checked exceptions still exist in Java APIs; Kotlin call sites are not forced to handle/`throws`-declare them the Java way.

### 2.7 Coroutines vs threads/callbacks

Java’s concurrency story centers on threads, locks, and the JMM ([JLS §1 / §17](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)).

Kotlin adds **coroutines**: suspending functions (`suspend`) pause without blocking a thread; builders (`launch`/`async`) and structured concurrency live mainly in `kotlinx.coroutines` ([Coroutines overview](https://kotlinlang.org/docs/coroutines-overview.html)). Mental model: write sequential async code; use fewer OS threads than one-thread-per-task callback styles.

### 2.8 Unsigned types (Kotlin language types)

Kotlin provides `UByte`/`UShort`/`UInt`/`ULong` (and related arrays/ranges) as language-level unsigned integer types ([Unsigned integer types](https://kotlinlang.org/docs/unsigned-integer-types.html)). Contrast with Java’s signed primitives + unsigned *methods* on `Integer`/`Long` (§1.3). Unsigned *arrays* require opt-in as experimental; scalar unsigned types and `UInt`/`ULong` ranges are documented as stable on that page.

### 2.9 Interop summary (building on Java, not replacing it)

| Direction | Behavior |
| --- | --- |
| Kotlin → Java | Call Java APIs naturally; getters/setters as properties; `void` → `Unit` ([Java interop](https://kotlinlang.org/docs/java-interop.html)) |
| Java → Kotlin | Usable from Java with some naming/`@Jvm*` conventions (see [Calling Kotlin from Java](https://kotlinlang.org/docs/java-to-kotlin-interop.html)) |
| Null bridge | Platform types + nullability annotations |
| Bytecode | JVM target emits Java-compatible bytecode ([FAQ](https://kotlinlang.org/docs/faq.html)) |

Official “issues addressed vs Java” list also includes: invariant arrays, proper function types, no checked exceptions, separate read-only vs mutable collection interfaces, declaration-site variance ([Comparison to Java](https://kotlinlang.org/docs/comparison-to-java.html)).

### 2.10 Mental map: Java rule → Kotlin delta

| Java rule (§1) | Kotlin stance |
| --- | --- |
| References may always be null | Nullability in the type system (`T` vs `T?`) |
| Verbose getters / value objects | Properties; `data class` |
| Fixed operators only | Optional `operator` overloads |
| Checked `throws` | Unchecked from Kotlin; still call Java APIs |
| Threads + callbacks | Coroutines / `suspend` (library + language) |
| Classes open for subclassing by default | `final` by default; opt-in with `open` |
| Package-private default | `public` default; `internal` for modules |
| No unsigned int primitives | `UInt` / friends |
| JVM bytecode | Same platform; interoperable |

---

## Sources

### Java / JVM (Oracle)

- [The Java Language Specification, Java SE 21 — Introduction](https://docs.oracle.com/javase/specs/jls/se21/html/jls-1.html)
- [JLS §4 Types, Values, and Variables](https://docs.oracle.com/javase/specs/jls/se21/html/jls-4.html)
- [JLS §10 Arrays](https://docs.oracle.com/javase/specs/jls/se21/html/jls-10.html)
- [JLS §11 Exceptions](https://docs.oracle.com/javase/specs/jls/se21/html/jls-11.html)
- [JLS §15 Expressions](https://docs.oracle.com/javase/specs/jls/se21/html/jls-15.html)
- [Java Virtual Machine Specification, Java SE 21 — Introduction](https://docs.oracle.com/javase/specs/jvms/se21/html/jvms-1.html)
- [Primitive Data Types (Java Tutorials)](https://docs.oracle.com/javase/tutorial/java/nutsandbolts/datatypes.html)
- [Passing Information to a Method or a Constructor](https://docs.oracle.com/javase/tutorial/java/javaOO/arguments.html)
- [Controlling Access to Members of a Class](https://docs.oracle.com/javase/tutorial/java/javaOO/accesscontrol.html)
- [Integer (Java SE 21 API) — unsigned helpers](https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/Integer.html)
- [HotSpot GC Tuning Guide — Introduction](https://docs.oracle.com/en/java/javase/21/gctuning/introduction-garbage-collection-tuning.html)

### Kotlin (JetBrains / kotlinlang.org)

- [FAQ](https://kotlinlang.org/docs/faq.html) (JVM bytecode, Java interop, current version)
- [Comparison to Java](https://kotlinlang.org/docs/comparison-to-java.html)
- [Null safety](https://kotlinlang.org/docs/null-safety.html)
- [Calling Java from Kotlin](https://kotlinlang.org/docs/java-interop.html)
- [Properties](https://kotlinlang.org/docs/properties.html)
- [Data classes](https://kotlinlang.org/docs/data-classes.html)
- [Functions](https://kotlinlang.org/docs/functions.html) (defaults, named args)
- [Type checks and casts](https://kotlinlang.org/docs/typecasts.html)
- [Conditions and loops](https://kotlinlang.org/docs/control-flow.html) (`when`)
- [Sealed classes](https://kotlinlang.org/docs/sealed-classes.html)
- [Extensions](https://kotlinlang.org/docs/extensions.html)
- [Operator overloading](https://kotlinlang.org/docs/operator-overloading.html)
- [Inheritance](https://kotlinlang.org/docs/inheritance.html)
- [Visibility modifiers](https://kotlinlang.org/docs/visibility-modifiers.html)
- [Exceptions](https://kotlinlang.org/docs/exceptions.html)
- [Coroutines overview](https://kotlinlang.org/docs/coroutines-overview.html)
- [Unsigned integer types](https://kotlinlang.org/docs/unsigned-integer-types.html)
- [Classes](https://kotlinlang.org/docs/classes.html)

### Source gaps

- **“Java has no operator overloading”:** Oracle does not publish a single negative sentence of that form; the claim follows from operators being a fixed language construct ([JLS §15](https://docs.oracle.com/javase/specs/jls/se21/html/jls-15.html)) with no user-defined operator mechanism, contrasted with Kotlin’s explicit [`operator`](https://kotlinlang.org/docs/operator-overloading.html) feature.
- **C / C++ / C# / JavaScript contrasts:** Kept brief and framed as orientation against Java’s own rules. Strong normative claims about those languages were not chased through their full specs except where Java’s JLS itself names C/C++ (e.g. GC vs `free`/`delete`, boolean control flow, `char[]` vs C strings).
- **Calling Kotlin from Java:** Linked but not expanded; see [kotlinlang.org java-to-kotlin-interop](https://kotlinlang.org/docs/java-to-kotlin-interop.html) for `@JvmStatic`, file façades, etc.
