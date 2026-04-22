# Politika — DAG Visualization

This branch serves the GitHub Pages site at **https://hyeong-soo.github.io/politika/**.

The page renders a D3.js interactive DAG that shows how historical events (사건) causally led to legislation (법률). Each node is a git commit on `main`; octopus-merge commits represent laws whose parents are the triggering events.

## Structure

| File | Purpose |
|------|---------|
| `index.html` | D3.js visualization page (pure static, no build step) |
| `data.json` | Pre-extracted DAG snapshot from `main` |
| `build.sh` | Script to regenerate `data.json` from the live git history |

## Regenerating after new events/laws are added

When new event or law commits are added to `main`, update the visualization:

```bash
# 1. From the main branch checkout, regenerate data.json
bash build.sh /path/to/politika-repo data.json

# 2. Switch to gh-pages worktree and update
cp data.json /path/to/gh-pages-worktree/
cd /path/to/gh-pages-worktree
git add data.json
git commit -m "data: regenerate DAG snapshot"
git push origin gh-pages
```

GitHub Pages will redeploy automatically within ~1 minute.

## Local preview

```bash
cd /path/to/gh-pages-worktree
python3 -m http.server 8000
# open http://localhost:8000
```
