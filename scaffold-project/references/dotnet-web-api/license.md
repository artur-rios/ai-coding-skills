# LICENSE

The default follows **the author** `SKILL.md` resolved in step 0 (`git config user.name`):

- **The author is Artur Rios** → the **Artur Rios Attribution License** below.
- **Anyone else** → **MIT**, with the author as the copyright holder. Never default another
  person's project to the Artur Rios Attribution License — it would make them credit someone else
  for their own work.

Whatever the user picks overrides the default. For the **Artur Rios Attribution License**, write the
text below to `LICENSE` at the repository root, verbatim, with `<year>` set to the current year. Its
copyright holder and attribution clause are fixed to Artur Rios — do not substitute another name in
it; a user who is not Artur Rios and wants their own name on the license wants MIT.

For **MIT** or **AGPL**, write the standard text instead (never paraphrase a license), with
`Copyright (c) <year> <holder>` — the holder is the author, or the copyright holder the user gave
when `git config user.name` is unset. For **Custom Commercial**, write it from the answers to the
follow-up questions.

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

## The README's license badge and section

The badge links to `LICENSE` on `main` through the forge's file-link base from `SKILL.md` step 3 —
`<repo-url>/blob/main` on GitHub, `<repo-url>/src/branch/main` on Forgejo / Gitea,
`<repo-url>/-/blob/main` on GitLab — written `<file-link base>` below.

For the Artur Rios Attribution License:

```markdown
[![License: Attribution](https://img.shields.io/badge/License-Attribution-blue.svg)](<file-link base>/LICENSE)
```

```markdown
## License

This project is licensed under the [Artur Rios Attribution License](./LICENSE). It is free and open source: you may view, use, fork, modify, and extend it, provided you credit the author, Artur Rios, with a link to [artur-rios.tech](https://artur-rios.tech) or [github.com/artur-rios](https://github.com/artur-rios).
```

For any other license — MIT, the default for everyone else, included — swap the badge label and
colour (e.g. `License-MIT-green`, `License-AGPL_v3-blue`), keep the same link, and write:
`This project is licensed under the <license>. A copy of the license is available at
[LICENSE](./LICENSE) in the repository.`
