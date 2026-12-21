# codeigniter3-extended.github.io

Landing page for the [CodeIgniter 3 Extended](https://github.com/codeigniter3-extended/codeigniter) project.

A Jekyll site, built automatically by GitHub Pages from the `main` branch.
The layout follows the classic codeigniter.com landing page.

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
Gemfile                Dependencies for local development
```

## Preview locally

### With Docker (no Ruby needed)

Build the site:

```sh
docker run --rm --entrypoint "" --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e JEKYLL_NO_BUNDLER_REQUIRE=true \
  -e PATH=/usr/gem/bin:/usr/local/bundle/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  -v "$PWD":/srv/jekyll -w /srv/jekyll \
  jekyll/jekyll:4.2.2 jekyll build
```

Then serve the output:

```sh
python3 -m http.server 4000 --directory _site
```

### With local Ruby

```sh
bundle install
bundle exec jekyll serve
```

Then open <http://localhost:4000>.

## Updating for a new release

Update `version` and `release_date` in `_config.yml`. Download links, hero text,
well text and footer links are generated from those values.

## User guide

Documentation links point to `/user_guide/`. The built user guide is synced
into that folder via CI/CD.
