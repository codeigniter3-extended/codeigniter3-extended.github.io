# codeigniter3-extended.github.io

Landing page for the [CodeIgniter 3 Extended](https://github.com/codeigniter3-extended/codeigniter) project.

A Jekyll site built and deployed manually via GitHub Actions. The `user_guide`
is taken from the latest CodeIgniter 3 Extended release archive.
The layout follows the classic codeigniter.com landing page.

## Deploy

The workflow only runs when triggered manually (not on push):

- GitHub → Actions → **Build and deploy GitHub Pages** → **Run workflow**, or
- `gh workflow run pages.yml`

## Structure

```
_config.yml            Site config: title, links, release version & date
index.html             Page with front matter, includes the sections below
_layouts/default.html  Base HTML layout (head, nav, content, footer)
_includes/             Page sections: nav, hero, wells, features, footer
assets/css/style.css   Styles
assets/js/main.js      Mobile nav toggle
assets/img/            CodeIgniter logo and favicon
assets/fonts/          Raleway (self-hosted, latin subset)
scripts/               Fetch user_guide from a release archive
.github/workflows/     Build & deploy GitHub Pages workflow
Gemfile                Dependencies for local development
```

## Preview locally

### With Docker (no Ruby needed)

Build the site, add the user guide, then serve the output:

```sh
docker run --rm --entrypoint "" --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e JEKYLL_NO_BUNDLER_REQUIRE=true \
  -e PATH=/usr/gem/bin:/usr/local/bundle/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  -v "$PWD":/srv/jekyll -w /srv/jekyll \
  jekyll/jekyll:4.2.2 jekyll build

./scripts/fetch-user-guide.sh
python3 -m http.server 4000 --directory _site
```

Then open <http://localhost:4000>.

### With local Ruby

```sh
bundle install
bundle exec jekyll build
./scripts/fetch-user-guide.sh
python3 -m http.server 4000 --directory _site
```

## Updating for a new release

Update `version` and `release_date` in `_config.yml`. Download links, hero text,
well text and footer links are generated from those values. The user guide is
fetched automatically from the latest GitHub release.

## User guide

Documentation links point to `/user_guide/`. The GitHub Actions workflow builds
the Jekyll site, then runs `scripts/fetch-user-guide.sh`, which looks up the
latest release via the GitHub API
(`repos/codeigniter3-extended/codeigniter/releases/latest`), downloads its
`CodeIgniter-<version>.zip`, extracts the `user_guide/` folder and places it in
`_site/user_guide/` before deploying to GitHub Pages.

To fetch a specific version instead, pass it as an argument:
`./scripts/fetch-user-guide.sh 3.1.14`.

To preview the user guide locally, run `./scripts/fetch-user-guide.sh` after
building `_site` (as shown above).
