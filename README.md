# MoonBit Onboarding

Standalone onboarding documentation prototype for MoonBit 1.0, built with the exact Sphinx + MyST setup used by [`moonbitlang/moonbit-docs`](https://github.com/moonbitlang/moonbit-docs).

## Repository Layout

- `next/`: Sphinx configuration (`conf.py`, `Makefile`, `requirements.txt`, `_ext/`, `_static/`), MyST pages (`index.md`, `tutorial/`), and verified MoonBit source projects (`sources/`).
- `scripts/verify.sh`: Checks and tests every project in `next/sources/`, runs the Node.js WasmGC check, and builds the Sphinx HTML site with warnings as errors.
- `scripts/check_prose.py`: Audits every Markdown page in `next/` for sentence length limits and banned clichés.
- `wrangler.jsonc`: Cloudflare Workers Static Assets configuration targeting `next/_build/html`.
- `PORTING.md`: 1:1 instructions for dropping `next/tutorial/` and `next/sources/` directly into `moonbitlang/moonbit-docs/next/`.

## Local Build and Verification

Run full verification (MoonBit checks/tests, Node.js WasmGC test, and Sphinx HTML build):

```bash
./scripts/verify.sh
```

Build only the HTML site:

```bash
cd next && uv run --with-requirements requirements.txt make html
```

Open `next/_build/html/index.html` to preview the rendered site.

Run the prose audit:

```bash
python3 scripts/check_prose.py
```

## Porting Into `moonbitlang/moonbit-docs`

See [PORTING.md](./PORTING.md) for the exact file mapping, internal link conversion table, `toctree` changes, and i18n update steps.
