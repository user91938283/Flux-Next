# Changelog

All notable changes to Flux Next are recorded here.

## v0.4.0

### Added

- Path-based module lookup. Every ModuleScript is indexed by its flat name and by its dot-separated path relative to the entry script; `ReplicatedStorage.Shared` uses the `Shared.` prefix. Exact paths win, unique flat names still resolve, and ambiguous flat names error with every candidate path.
- Connection objects from `network:on` and `network:onCall` with `Disconnect()`. A connection removes only the registration that created it.
- `options.replace = true` for deliberate duplicate registration.
- `Flux.stats` and `Flux.stats.reset()` on the server. Stats are grouped by channel and record `calls`, `errors`, `rejected`, and `rateLimited`.
- Handler error containment with `xpcall` and `debug.traceback`. Handler errors are reported through `Flux.onViolation` with the action and `UserId`, do not kick, and return `nil` for function handlers.

### Changed

- Registering the same action twice on the same channel now errors instead of silently overwriting the previous handler. Use `options.replace = true` where replacement is intended.
- Duplicate flat module names no longer fail loader startup. They fail only when an ambiguous flat name is requested; exact paths always resolve.
- `Shared.` is a reserved module path prefix for `ReplicatedStorage.Shared`.

### Breaking changes

- Duplicate action registration is now an error.
- A function handler that errors now returns `nil` to the client instead of propagating the error.
- Modules under a top-level `Shared` folder in the entry tree are rejected because `Shared.` is reserved for `ReplicatedStorage.Shared`.

### Tests and documentation

- Added regression tests for path lookup, ambiguous and duplicate module paths, duplicate registration, replacement, disconnect identity, handler errors, and stats.
- Documented module path resolution, duplicate registration, connection objects, stats semantics, and the v0.4.0 release behavior.

## v0.3.1

- Guard authorization now allows only boolean `true`.
- Extra positional arguments are rejected when a schema is present.
- Added a 16 KB total string payload cap.
- Client-controlled log values are sanitized and repeated default warnings are aggregated.
- Renamed protocol terminology to session seed, salts, and checksum.
- Documented the OGSF alignment and the checksum layer limits.
