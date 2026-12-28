// Turns a problem report sent by the app into an issue of the repository,
// or into a comment on the open issue of the same problem. The app writes
// the text and the user reads it before sending: this only checks it and
// adds the labels.

interface Env {
  /** Fine-grained token with Issues: read and write on GITHUB_REPO only. */
  GITHUB_TOKEN: string;
  /** "owner/name". */
  GITHUB_REPO: string;
  REPORTS: { limit(options: { key: string }): Promise<{ success: boolean }> };
}

interface Report {
  kind: "auto" | "manual";
  title: string;
  body: string;
  fingerprint?: string;
}

const maxTitle = 120;
const maxBody = 20000;

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (request.method !== "POST" || url.pathname !== "/report") {
      return answer(404, { error: "not found" });
    }
    if (!request.headers.get("X-App")?.startsWith("open-statale/")) {
      return answer(403, { error: "unknown client" });
    }
    const ip = request.headers.get("CF-Connecting-IP") ?? "unknown";
    if (!(await env.REPORTS.limit({ key: ip })).success) {
      return answer(429, { error: "too many reports" });
    }

    const report = parse(await request.text());
    if (typeof report === "string") return answer(400, { error: report });

    try {
      const existing = report.fingerprint
        ? await findOpen(env, report.fingerprint)
        : null;
      if (existing) {
        await github(env, `/repos/${env.GITHUB_REPO}/issues/${existing.number}/comments`, {
          body: report.body,
        });
        return answer(200, { url: existing.html_url, number: existing.number, duplicate: true });
      }
      const issue = await github(env, `/repos/${env.GITHUB_REPO}/issues`, {
        // The app shows the same prefix (issueTitlePrefix) in its preview.
        title: `[Report] ${report.title}`,
        body: report.body,
        labels: ["app-report", report.kind === "auto" ? "automatic" : "manual"],
      });
      return answer(201, { url: issue.html_url, number: issue.number, duplicate: false });
    } catch (e) {
      console.error(e);
      return answer(502, { error: "github unavailable" });
    }
  },
};

/** The report in [text], or why it isn't one. */
function parse(text: string): Report | string {
  if (text.length > maxBody + 2000) return "too large";
  let value: unknown;
  try {
    value = JSON.parse(text);
  } catch {
    return "not json";
  }
  const r = value as Partial<Report>;
  if (r.kind !== "auto" && r.kind !== "manual") return "bad kind";
  if (typeof r.title !== "string" || !r.title.trim()) return "no title";
  if (typeof r.body !== "string" || !r.body.trim()) return "no body";
  if (r.body.length > maxBody) return "body too long";
  if (r.fingerprint !== undefined && !/^[0-9a-f]{8}$/.test(r.fingerprint)) {
    return "bad fingerprint";
  }
  return {
    kind: r.kind,
    // One line: GitHub titles have no newlines.
    title: r.title.replace(/\s+/g, " ").trim().slice(0, maxTitle),
    body: r.body,
    fingerprint: r.fingerprint,
  };
}

/** The open issue whose body has the fingerprint, if any. */
async function findOpen(env: Env, fingerprint: string) {
  const q = `repo:${env.GITHUB_REPO} is:issue is:open in:body "fp-${fingerprint}"`;
  const found = await github(env, `/search/issues?q=${encodeURIComponent(q)}&per_page=1`);
  return (found.items?.[0] as { number: number; html_url: string } | undefined) ?? null;
}

async function github(env: Env, path: string, body?: unknown) {
  const response = await fetch(`https://api.github.com${path}`, {
    method: body === undefined ? "GET" : "POST",
    headers: {
      Authorization: `Bearer ${env.GITHUB_TOKEN}`,
      Accept: "application/vnd.github+json",
      "X-GitHub-Api-Version": "2022-11-28",
      "User-Agent": "open-statale-report",
      ...(body === undefined ? {} : { "Content-Type": "application/json" }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response.ok) {
    throw new Error(`GitHub ${response.status}: ${await response.text()}`);
  }
  return (await response.json()) as any;
}

function answer(status: number, data: unknown): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
