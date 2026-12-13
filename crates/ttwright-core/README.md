# ttwright-core

The TTW and MPI installer library: MPI packages, manifests, checks, asset operations, archives, resume.

Part of [ttwright-rs](https://github.com/JorisJonkers-dev/ttwright-rs), a Rust installer for Tale of Two Wastelands and
other MPI packages, a rewrite of [SulfurNitride/TTW_Linux_Installer](https://github.com/SulfurNitride/TTW_Linux_Installer).
The crates are released together with one version number, so use the same version of every `ttwright-*` crate you depend on.
You need your own copy of the games; no game files are included.

```sh
cargo add ttwright-core
```

The library entry point is `ttwright_core::api::install`. The optional feature `ffmpeg-audio` adds an in-process FFmpeg audio backend
(for benchmarking; it needs FFmpeg to build).

GPL-3.0-only.
