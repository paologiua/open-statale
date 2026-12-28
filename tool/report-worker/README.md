# report-worker

A Cloudflare Worker that turns the problem reports of the app into issues of
this repository. It holds the GitHub token, so the app has none. The free
Workers plan is enough.

The app composes the text and shows it to the user before sending; the
Worker only checks it (size, fields, at most 3 reports a minute from the
same address) and adds the labels `app-report` and `automatic` or
`manual`. A report with the fingerprint of an open issue (`fp-…` in its
body) becomes a comment on it instead of a new issue.

## Deploy

1. On GitHub, create a fine-grained personal access token: only this
   repository, permission **Issues: Read and write**, nothing else. Create
   the labels `app-report`, `automatic` and `manual` in the repository.
2. Here:

   ```sh
   npm install
   npx wrangler login
   npx wrangler secret put GITHUB_TOKEN   # paste the token
   npx wrangler deploy
   ```

3. The app sends to `https://open-statale-report.paologiua.workers.dev/report`
   (`WorkerIssueReporter.defaultEndpoint`). To try another Worker:

   ```sh
   flutter run --dart-define=REPORT_URL=https://….workers.dev/report
   ```

## Try it

`npx wrangler dev`, with the token in `.dev.vars` (`GITHUB_TOKEN=…`) and
`GITHUB_REPO` pointed at a test repository, then:

```sh
curl -X POST localhost:8787/report \
  -H 'X-App: open-statale/test' -H 'Content-Type: application/json' \
  -d '{"kind":"manual","title":"Prova","body":"Una prova"}'
```
