# byreynolds.uk

The public holding page for Jacob Reynolds: [byreynolds.uk](https://byreynolds.uk).

This is the concise, public-facing overview. The more detailed and private portfolio is at [portfolio.byreynolds.uk](https://portfolio.byreynolds.uk), with its source in the [`portfolio`](https://github.com/CoderOneTwoThree/portfolio) repository.

The two sites are deliberately linked in both directions:

- [byreynolds.uk](https://byreynolds.uk) — general landing page and selected public links.
- [portfolio.byreynolds.uk](https://portfolio.byreynolds.uk) — detailed portfolio and project archive.

## Local preview

This is a dependency-free static page. From the repository root:

```sh
python3 -m http.server 4173
```

Then open <http://localhost:4173>.

## Deployment

The page is served from the existing Hetzner host by Caddy. The byreynolds.uk
route and its Cloudflare origin certificate are permanent entries in the
server's Caddyfile, so deploying is only a file sync:

```sh
./deploy.sh
```

It syncs the public files to `/opt/Byreynolds` and touches nothing else.
