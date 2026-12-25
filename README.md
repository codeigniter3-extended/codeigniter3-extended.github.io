# codeigniter3-extended.github.io

Landing page for the [CodeIgniter 3 Extended](https://github.com/codeigniter3-extended/codeigniter) project.

A Hugo site built and deployed by GitHub Actions. The `user_guide` is taken
from the latest CodeIgniter 3 Extended release archive.
The layout follows the classic codeigniter.com landing page.

## Deploy

The workflow does not run on every push. It is triggered by:

- Manual run: GitHub → Actions → **Build and deploy GitHub Pages** → **Run workflow**,
  or `gh workflow run pages.yml`
- `repository_dispatch` event `framework-release` sent by the framework repo's
  release workflow
- A scheduled check every 10 minutes, which rebuilds only when the latest
  framework release differs from the version shown on the live site

For instant rebuilds after a framework release, add a fine-grained personal
access token as the `PAGES_DISPATCH_TOKEN` secret in the
`codeigniter3-extended/codeigniter` repository. The token needs **Contents: read
and write** access to `codeigniter3-extended/codeigniter3-extended.github.io`.
The framework release workflow sends the dispatch; if the secret is missing it
skips the dispatch and the scheduled check still picks up the release.

Before building, the workflow runs `scripts/update-release-info.sh`, which reads
the latest GitHub release and updates `version` and `release_date` in
`hugo.toml` for that build. The download links, hero text, well text, footer
and user guide therefore all follow the latest release.

## Structure

```
hugo.toml                 Hugo config: title, links, release version & date
content/_index.md         Home page front matter (title, description)
layouts/_default/baseof   Base HTML layout (head, nav, content, footer)
layouts/index.html        Home page template
layouts/partials/         Page sections: nav, hero, wells, features, footer
static/assets/css/        Styles
static/assets/js/         Mobile nav toggle
static/assets/img/        CodeIgniter logos
static/assets/fonts/      Raleway (self-hosted, latin subset)
static/favicon.ico        Site favicon (served at /favicon.ico)
scripts/                  Update release info & fetch user_guide from GitHub releases
.github/workflows/        Build & deploy GitHub Pages workflow
```

## Preview locally

The workflow uses Hugo version `0.173.1`. Either install
[Hugo](https://gohugo.io/installation/) or use the official Docker image
(`ghcr.io/gohugoio/hugo:v0.173.1`).

### With Docker (no Hugo install needed)

Create the cache directory once to avoid permission issues:

```sh
mkdir -p "$HOME/.cache/hugo_cache"
```

Build the site, add the user guide, then serve the output:

```sh
docker run --rm -v "$PWD":/project -v "$HOME/.cache/hugo_cache":/cache \
  ghcr.io/gohugoio/hugo:v0.173.1 build --gc
./scripts/fetch-user-guide.sh
python3 -m http.server 4000 --directory public
```

Then open <http://localhost:4000>.

For live reload of the landing page (without the user guide):

```sh
docker run --rm -v "$PWD":/project -v "$HOME/.cache/hugo_cache":/cache \
  -p 1313:1313 ghcr.io/gohugoio/hugo:v0.173.1 server --bind 0.0.0.0
```

Then open <http://localhost:1313>.

### With local Hugo

Build the site, add the user guide, then serve the output:

```sh
hugo --gc
./scripts/fetch-user-guide.sh
python3 -m http.server 4000 --directory public
```

Then open <http://localhost:4000>.

For live reload of the landing page (without the user guide):

```sh
hugo server
```

## Updating for a new release

Nothing to do for deployments: the workflow pulls the latest release version,
release date and user guide automatically. `version` and `release_date` in
`hugo.toml` remain as fallback values for local builds; update them there too
if you want local previews to match the latest release.

## User guide

Documentation links point to `/user_guide/`. The GitHub Actions workflow builds
the Hugo site into `public/`, then runs `scripts/fetch-user-guide.sh`, which
looks up the latest release via the GitHub API
(`repos/codeigniter3-extended/codeigniter/releases/latest`), downloads its
`CodeIgniter-<version>.zip`, extracts the `user_guide/` folder and places it in
`public/user_guide/` before deploying to GitHub Pages.

To fetch a specific version instead, pass it as an argument:
`./scripts/fetch-user-guide.sh 3.1.14`.

To preview the user guide locally, run `./scripts/fetch-user-guide.sh` after
building `public/` (as shown above).
