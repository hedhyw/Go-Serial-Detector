# AGENTS.md

Guidance for AI coding agents working in this repository.

## What this project is

`Go-Serial-Detector` (module `github.com/hedhyw/Go-Serial-Detector`) is a
Go library that lists active serial ports on Linux (`/dev/ttyS*`,
`/dev/ttyUSB*`). It tries three data sources in order and returns the
first successful result:

1. procfs (`/proc/tty/driver/serial`, `/proc/tty/driver/usbserial`) —
   requires root privileges;
2. udev (`/dev/serial/by-id` symlinks) — works for regular users;
3. sysfs (`/sys/class/tty/ttyUSB*`, drivers read from `device/uevent`) —
   last resort, lists only USB serial adapters.

## Public API (import paths)

- `github.com/hedhyw/Go-Serial-Detector/pkg/v1/serialdet` — current API:
  - `serialdet.List() ([]SerialPortInfo, error)` — returns active serial
    ports.
  - `SerialPortInfo.Description() string` — serial ID or driver name.
  - `SerialPortInfo.Path() string` — absolute device path, e.g.
    `/dev/ttyUSB1`.
  - `serialdet.Error` — a string-based error type usable as `const`;
    package errors: `ErrPermissionDenied`,
    `ErrInvalidInformationHeader`, `ErrInvalidRow`, `ErrDriverNotDefined`.
- `github.com/hedhyw/Go-Serial-Detector/serialdet` — **deprecated**
  wrapper kept for backward compatibility; forwards to `pkg/v1/serialdet`.
  Do not use it in new code and do not remove it.

The module path capitalization (`Go-Serial-Detector`) is intentional and
must not be changed — it would break existing importers.

## Platform support / build tags

Linux only. Platform-specific code lives in `*_linux.go` files (filename
suffix build constraint, no explicit `//go:build` tags). On any other
GOOS the `pkg/v1/serialdet` package does not compile because the
platform `list()` implementation is missing. CI runs on Linux.

## Layout

```
serialdet/           # deprecated compatibility wrapper
pkg/v1/serialdet/    # public API (v1): List, SerialPortInfo, errors
example/             # runnable example: prints detected ports
```

## Commands

```sh
make lint   # golangci-lint (installed into ./bin on first run)
make test   # tests with -race and coverage across pkg/...
make        # lint + test
```

Tests are pure unit tests (procfs format parsing, error type); they do
not require serial hardware or root. Do not add tests that depend on
real devices being present.

Go version: see `go.mod`. After changing dependencies run `go mod tidy`.
Use conventional commit messages (`feat:`, `fix:`, `chore:`, `docs:`, …).
