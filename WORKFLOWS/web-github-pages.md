# Web / GitHub Pages Workflow

Applies to sites published via GitHub Pages (static HTML, Next.js `output: 'export'`,
Vite, etc.).

## 1. Build and verify locally

Run the project's production build (check `package.json` scripts or project
`AGENTS.md`), e.g.:

```powershell
npm ci
npm run build
```

Verify the expected output exists (`out/index.html`, `dist/index.html`, etc.).
For Next.js projects with auto-generated agent rules in `AGENTS.md`, keep that
generated block intact and commit it with your changes.

If the site has a dev/preview server, use it to check the rendered pages and any
interactive behaviour before pushing.

## 2. Encoding check

For hand-edited HTML/CSS/JS files, run:

```powershell
powershell -NoProfile -File D:\GitHub-Projects\Alex-Agent-Framework\scripts\verify-utf8.ps1 -Path .
```

Fix any hits before committing (see `encoding-safety.md`).

## 3. Commit and push

```powershell
git status --short
git add -A
git commit -m "<clear summary of user-visible changes>"
git push origin main
```

GitHub Pages Actions workflows typically trigger on pushes to `main` (or
`workflow_dispatch`). If a workflow has `concurrency: cancel-in-progress: false`,
do not cancel a running deployment halfway through.

## 4. Verify the deploy

```powershell
gh run list --workflow=deploy.yml --limit 3
gh run view <run-id>
```

Confirm the build and deploy jobs succeeded, then open the Pages URL (or check
with `Invoke-WebRequest`) to verify the live site serves the new content.

## Notes

- Do not commit generated output directories (`out/`, `dist/`, `.next/`) unless
  the project intentionally publishes from a branch.
- For a repo named `<user>.github.io`, `BASE_PATH` is empty; other repos set
  `BASE_PATH` to the repo name.
