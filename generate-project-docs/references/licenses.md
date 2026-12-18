# Creating a LICENSE

Only when the user asked for a license and none exists. Write to `LICENSE` at the repo root.

- Copyright holder: the author name (see `references/identity.md`) — except for the Artur Rios Attribution
  License, whose copyright line and attribution clause are fixed to Artur Rios
- Year: current year (from the system date)

## Artur Rios Attribution License (the default for Artur Rios's own projects)

Offered — as the default — only when the author resolved by `references/identity.md` is Artur Rios: its copyright line
and attribution clause name him. For anyone else the default is MIT (below).

Not an SPDX license — write this text verbatim, filling only `<year>`:

```text
Artur Rios Attribution License

Copyright (c) <year> Artur Rios (https://artur-rios.tech)

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to view,
use, copy, fork, modify, extend, merge, publish, distribute, sublicense, and/or
sell copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

1. Attribution. Any copy, fork, derivative work, or product that uses the
   Software, in whole or in substantial part, must give clear and visible
   credit to the original author, Artur Rios, including a link to at least one
   of the following:

     - https://artur-rios.tech
     - https://github.com/artur-rios

   The credit must appear in a reasonable place for the medium, such as the
   project's README, documentation, "About" or credits section, or the header
   of the distributed source files.

2. Notice. This license notice shall be included in all copies or substantial
   portions of the Software.

No other restrictions apply. The Software is free and open source.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHOR OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Getting the exact text (SPDX licenses)

Use the canonical SPDX text. If you can fetch it, pull from
`https://raw.githubusercontent.com/spdx/license-list-data/main/text/<SPDX-ID>.txt` (e.g. `MIT.txt`,
`Apache-2.0.txt`, `GPL-3.0-only.txt`, `BSD-3-Clause.txt`) and fill placeholders. Otherwise use the
templates below / your own knowledge of the standard text — never paraphrase a license.

## MIT (the default for everyone else)

```text
MIT License

Copyright (c) <year> <author-name>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Other licenses

- **Apache-2.0** — full standard text; the copyright line goes in the appendix. Add a `NOTICE` file if
  the user wants attribution notices.
- **GPL-3.0** — full standard text; add the standard per-file header notice if the user asks.
- **BSD-3-Clause** — fill `<year>` and `<author-name>` in the copyright line.

After writing the file, the README's **Legal** section becomes applicable — add it (see
`fixed-sections.md`) and set the license badge accordingly (see `identity.md`).
