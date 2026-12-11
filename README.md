# eps-library-quickref

A skill for Modelica agents working with **供配电通用库 V1.0** (EPSLibrary, a spacecraft electrical power
system library) in Sysplorer 2026b. It supplies verified class names, port names, parameter meanings,
modeling conventions and a list of library defects, so the agent does not have to browse the library
source to find out how a component is wired.

Current version: **1.1.0** (see `SKILL.md` front matter). Verified against Sysplorer 2026b,
Modelica 4.0.0.TY.1, 供配电通用库 V1.0 (239 `.mo`, 245 classes checked 2026-12-11).

## Contents

| Path | Content |
|---|---|
| `SKILL.md` | Entry point: 7 hard rules, minimal template, load timetable format |
| `references/eps-catalog.md` | Class catalog by package: ports (including inherited ones), key parameters, built-in telemetry outputs; plus the classes that do not work under MSL 4.0 |
| `references/eps-pitfalls.md` | 10 measured pitfalls, all of the "compiles and simulates but the result is wrong" kind |
| `references/eps-conventions.md` | The library's own modeling conventions: naming, SI types, description strings, telemetry, package structure |
| `templates/eps-examples.md` | 5 complete models that pass check and simulate |
| `tests/test-tasks.md` | 10 modeling tasks with reference answers and reference curves |

## Install

Copy the whole directory to the sidebar's skill folder (keep the directory name):

```
%USERPROFILE%\.mworks\mogick\Sysplorer\skills\eps-library-quickref\
```

## Why this skill exists

The library loads under MSL 4.0 without conversion (223 of 245 non-package classes check clean), but it
carries traps that source reading does not reveal — components that compile, simulate to completion, and
return zero or a wrong value:

- `SolarCell_Std.SolarCellArea` defaults to `1e-4` cm², so output is 0 unless set.
- An unconnected `heatPort` on a solar cell or wing likewise gives 0.
- `Battery.Components.SOC` omits `Np` in its capacity limit, so SOC stays at its initial value when `Np > 1`.
- 9 classes have **array** ports; connecting whole arrays is legal Modelica but silently drops a return path.
- `MEA` has its scaling hard-coded, so it only suits a ~100 V bus.

All of these are documented in `references/eps-pitfalls.md` with the measured numbers.

## Measured effect

Evaluated on the 10 tasks in `tests/`, 6 samples per task, with a multi-turn agent that could really call
`check_model` / `simulate_model` / `lookup_class` against Sysplorer. Both arms could look up whether a class
name exists, so the skill's gain comes from structure, ports, parameters and conventions — not name discovery.

| | Correct (sim matches reference curves) |
|---|---|
| Without the skill | 18/60 |
| With the skill (1.0.0) | 52/60 |

Paired by task: **+57 percentage points, 95% CI [+28, +82]**.

Without the skill the agent spent its tool budget browsing the library: 15.5 tool calls per task on average,
14.8 of them class lookups, and 15 of 60 runs produced no code at all before the budget ran out. With the
skill: 4.2 tool calls, no empty answers.

Version 1.1.0 added the full array-port list after 1.0.0 was evaluated; re-running task `E09` alone with
1.1.0 took it from 2/6 to 6/6. That number is a post-hoc fix measured after seeing the failure, so it is
reported separately and is **not** included in the 52/60 above.

## Scope and provenance

This repository contains **no library source code**. The catalog is an interface description — class names,
port names, parameter names and defaults — derived by loading the library in Sysplorer and reading its
public interface. 供配电通用库 V1.0 itself is not redistributed here and is not included.

## License

The skill text, catalog, pitfalls, templates and test tasks in this repository are released under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). 供配电通用库 and Sysplorer are the property of
their respective owners; nothing here grants rights to either.
