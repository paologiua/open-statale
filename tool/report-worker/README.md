# report-worker

A Cloudflare Worker that turns the problem reports of the app into issues of
this repository. It holds the GitHub token, so the app has none. The free
Workers plan is enough.

The app composes the text and shows it to the user before sending; the
Worker only checks it and adds the labels `app-report` and `automatic` or
`manual`. A report with the fingerprint of an open issue the Worker made
(`fp-…` in its body, label `app-report`) becomes a comment on it instead
of a new issue.

Anyone can call the Worker, so it accepts only what looks like a report of
the app (the sections `### Description` and `### Environment`, at most
20 000 characters), at most 3 a minute from the same address and
`DAILY_LIMIT` (50) a day from everyone, counted in the KV namespace
`REPORT_COUNTS`. Mentions (`@name`) and issue references (`#12`) are made
plain text, so a report never notifies anyone.

## Deploy

1. On GitHub, create a fine-grained personal access token: only this
   repository, permission **Issues: Read and write**, nothing else. Create
   the labels `app-report`, `automatic` and `manual` in the repository.
2. Here:

   ```sh
   npm install
   npx wrangler login
   npx wrangler kv namespace create REPORT_COUNTS   # put its id in wrangler.toml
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
  -d '{"kind":"manual","title":"Prova","body":"### Description\n\nUna prova\n\n### Environment\n\n- App: test"}'
```
