# Field Notes

Roger Amorim’s weekly blog about Cloud Engineering, Software Architecture, Security, DevOps, SRE, AI, and Angel Investing.

Every Markdown file in `posts/` becomes a page. For example, `posts/retry-budgets.md` becomes `/retry-budgets/`. You can change a title or date without changing the URL. Keep the filename stable once you share the link.

## Write a post

Run these commands from the repository root. The generator uses Ruby with its bundled RDoc library. There are no package installation steps on macOS with the system Ruby.

```sh
ruby blog.rb new retry-budgets
```

Edit `drafts/retry-budgets.md`. Keep the metadata at the top. Use the date you want readers to see.

Use any of the seven topics above in the `topic` field. The filter recognizes their English, Portuguese and Spanish labels and displays them in the reader’s language. Custom topics appear automatically when you publish a post under them.

```markdown
---
title: "When retries make an outage worse"
date: "2026-12-29"
topic: "SRE"
summary: "What happens when three services each retry a failed request?"
art: wave
---

Write your opening paragraph here.

## Count the attempts

Three attempts at each of three layers can produce **27 calls**.
```

- Use lowercase letters, digits and single hyphens in the filename. The names `about`, `assets`, `index` and `404` are reserved.
- The optional `art` field picks a thumbnail from `wave`, `cubes`, `orbit` or `stairs`. Leave it out for an automatic selection.
- Use Markdown headings, links, lists and fenced code blocks. Place public diagrams in `assets/` and link to them with a path such as `/assets/diagram.svg`. Everything in that folder goes live.
- Drafts stay on this computer and are ignored by Git. If you make the repo public, everyone can read all committed files and their history, including the example articles in `examples/`.

### Preview locally

```sh
ruby blog.rb preview
open .preview/index.html
```

Rerun the preview command after saving changes and refresh the browser. The preview includes drafts and posts. When both folders are empty it shows four example articles. The production build only reads `posts/`.

### Publish

Move the finished file into `posts/` and push it to the production branch. **The push publishes the article immediately after a successful build, even if the date is in the future.**

```sh
mv -i drafts/retry-budgets.md posts/
sh bin/build
git add -- posts/retry-budgets.md
git commit -m "Publish the article on retry budgets"
git push origin main
```

You can also create or edit a file under `posts/` on [GitHub](https://github.com/roger-amorim-dv/blog) and merge it to `main`. Cloudflare runs the same checks either way.

## Writing in three languages

Keep the same filename for all versions of an article. Each Markdown file has its own title, topic, summary and body. Use the same date and artwork across translations.

| Language | New draft command | Published file | URL |
| --- | --- | --- | --- |
| English | `ruby blog.rb new retry-budgets` | `posts/retry-budgets.md` | `/retry-budgets/` |
| Brazilian Portuguese | `ruby blog.rb new retry-budgets pt-br` | `posts/pt-br/retry-budgets.md` | `/pt-br/retry-budgets/` |
| Spanish | `ruby blog.rb new retry-budgets es` | `posts/es/retry-budgets.md` | `/es/retry-budgets/` |

Move a translated draft into its matching folder when ready. For example, run `mkdir -p posts/pt-br` and then `mv -i drafts/pt-br/retry-budgets.md posts/pt-br/`. Commit and push as usual.

Readers can switch languages without losing their place in the archive. If a translation is missing, the page shows the available article with a language label. Each RSS feed includes only posts written in its language. The sitemap lists each published translation once.

## One-time Cloudflare Pages setup

1. Push this repository to GitHub with `git push -u origin main`. If the remote already contains changes, review and integrate those first.
2. In [Workers & Pages](https://dash.cloudflare.com/), select **Create application**, continue to **Pages**, then **Import an existing Git repository**. Connect GitHub and grant access to `roger-amorim-dv/blog`.
3. Use the settings below and select **Save and Deploy**.

| Setting | Value |
| --- | --- |
| Project name | `roger-amorim` if available, or another name you like |
| Production branch | `main` |
| Framework preset | None |
| Root directory | Leave blank (repository root) |
| Build command | `sh bin/build` |
| Build output directory | `dist` |

Cloudflare assigns a free `https://<project>.pages.dev` address. Check the URL on the deployment page. With no published posts, visitors see a short welcome and an RSS link. After publishing, check the article URL, `/feed.xml` and `/sitemap.xml`.

Cloudflare’s [Git integration](https://developers.cloudflare.com/pages/get-started/git-integration/) is the deployment pipeline. It runs the checks in `tests/check.rb` against temporary files, builds the site, then publishes only `dist/`. No GitHub Actions secrets are needed. Preview deployments of other branches can be publicly accessible, so keep private writing in `drafts/`.

## Use a custom domain later

If you own a domain, add it through **Pages → your project → Custom domains** and follow [Cloudflare’s DNS instructions](https://developers.cloudflare.com/pages/configuration/custom-domains/). Set the production environment variable `SITE_URL` to your HTTPS origin, for example `https://blog.example.com`, and redeploy. This updates canonical links, RSS, robots.txt and the sitemap. Article paths stay the same.

When using the default address, the build derives the public origin from Cloudflare’s `CF_PAGES_URL`. You can also set `SITE_URL` explicitly to the assigned Pages address. Local builds use `http://localhost:8000` unless you set an origin.

## Customize

Edit the author and profile links in `blog.rb`, the translated site text and biography in `templates/locales/`, and the styles in `assets/site.css`. Run `sh bin/build` after changes. The preview and production directories are regenerated, so keep your own files out of them.
