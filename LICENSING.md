<!-- SPDX-License-Identifier: MIT AND Apache-2.0 -->

# Licensing policy

`ciri` is a close downstream of GPL-3.0-or-later `niri`. This policy adds
dual MIT AND Apache-2.0 licensing for original downstream work without
attempting to relicense the niri-derived compositor.

## Inherited and pre-existing files

Code and documentation inherited from niri or another third party retain their
existing license, copyright notices, provenance, and authorship. Existing files
continue under the license identified by their SPDX header or, when they have
no header, by their recorded upstream provenance and applicable license file.
Never replace a third-party notice merely because the file is modified
downstream.

The compositor and its existing crates remain GPL-3.0-or-later. Their Cargo
package metadata therefore continues to report `GPL-3.0-or-later`.

## Original downstream work

New standalone files independently authored for `ciri` are dual-licensed
under the MIT License AND the Apache License, Version 2.0, and should carry:

```text
SPDX-License-Identifier: MIT AND Apache-2.0
```

The following current downstream files are dual-licensed
`MIT AND Apache-2.0`:

- `LICENSING.md`
- `UPSTREAM.md`

## Renamed and adapted upstream files

Upstream comparison against `upstream/main` shows the following files are
mechanical renames or adaptations of upstream `niri` files, not standalone
downstream work. They remain under GPL-3.0-or-later; the ciri rename and
delta hunks are contributed under `Apache-2.0 OR GPL-3.0-or-later` per the
rule below, so no whole-file dual `MIT AND Apache-2.0` SPDX header is
stamped on them. Each carries a provenance comment instead:

- `resources/ciri-portals.conf` (from `resources/niri-portals.conf`, minus `oo7-portal`)
- `resources/ciri-session` (from `resources/niri-session`)
- `resources/ciri.service` (from `resources/niri.service`)
- `resources/ciri.desktop` (from `resources/niri.desktop`)
- `resources/ciri-shutdown.target` (from `resources/niri-shutdown.target`)
- `resources/dinit/ciri`, `resources/dinit/ciri.target` (from `resources/dinit/niri*`)
- `resources/default-config.kdl` (from `resources/default-config.kdl`)
- `resources/rustdoc-index.html` (verbatim upstream; `niri_ipc` is the retained internal crate name)
- `ciri.spec.rpkg`, `flake.nix`, `Cargo.toml` (ciri identity and packaging deltas only)

A dual-licensed file may be incorporated into the GPL-3.0-or-later
compositor because both MIT and Apache-2.0 are GPLv3-compatible. That
compatibility does not permit the combined compositor to be redistributed
under the dual license alone.

## Contributions to existing files

By intentionally submitting a contribution to this repository, the
contributor licenses any independently copyrightable original material in the
contribution under Apache-2.0. When the contribution modifies an existing GPL
file, the contributor dual-licenses that material as
`Apache-2.0 OR GPL-3.0-or-later`. This keeps the combined file and compositor
distributable under GPL, so the file's existing GPL declaration stays
unchanged.

This is a license grant, not a transfer of copyright. A submission explicitly
marked `Not a Contribution` is excluded.

## Distribution

Every distribution of the assembled ciri compositor remains subject to
GPL-3.0-or-later and must include [LICENSE](LICENSE). Dual-licensed downstream
files retain both their MIT and Apache-2.0 licenses and require
[LICENSE-MIT](LICENSE-MIT) and [LICENSE-APACHE](LICENSE-APACHE) as well.
Relicensing the complete compositor
would require permission from all relevant niri copyright holders; this policy
does not claim or provide that permission.
