// Turns a problem report sent by the app into an issue of the repository,
// or into a comment on the open issue of the same problem. The app writes
// the text and the user reads it before sending: this only checks it and
// adds the labels.

interface Env {
  /** Fine-grained token with Issues: read and write on GITHUB_REPO only. */
  GITHUB_TOKEN: string;
  /** "owner/name". */
  GITHUB_REPO: string;
  /** Reports accepted in a day, from everyone together. */
  DAILY_LIMIT: string;
  REPORTS: { limit(options: { key: string }): Promise<{ success: boolean }> };
  REPORT_COUNTS: {
    get(key: string): Promise<string | null>;
    put(key: string, value: string, options?: { expirationTtl?: number }): Promise<void>;
  };
}

interface Report {
  kind: "auto" | "manual";
  title: string;
  body: string;
  fingerprint?: string;
}

const maxTitle = 120;
const maxBody = 20000;
/** The JSON around the body: kind, title, fingerprint, quotes. */
const maxRequest = maxBody * 2 + 2000;

/** The sections every report of the app has, in this order. */
const sections = ["### Description", "### Environment"];

const label = "app-report";

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (request.method !== "POST" || url.pathname !== "/report") {
      return answer(404, { error: "not found" });
    }
    if (!request.headers.get("X-App")?.startsWith("open-statale/")) {
      return answer(403, { error: "unknown client" });
    }
    // Before reading it, when the size is given; otherwise readLimited
    // stops at the limit.
    const length = Number(request.headers.get("Content-Length") ?? "0");
    if (length > maxRequest) return answer(413, { error: "too large" });
    const ip = request.headers.get("CF-Connecting-IP") ?? "unknown";
    if (!(await env.REPORTS.limit({ key: ip })).success) {
      return answer(429, { error: "too many reports" });
    }

    const text = await readLimited(request, maxRequest);
    if (text === null) return answer(413, { error: "too large" });
    const report = parse(text);
    if (typeof report === "string") return answer(400, { error: report });

    // Checked for valid reports, after the limit per address, and counted
    // once GitHub has taken them.
    if (await reportsToday(env) >= Number(env.DAILY_LIMIT || "50")) {
      return answer(429, { error: "too many reports today" });
    }

    try {
      const existing = report.fingerprint
        ? await findOpen(env, report.fingerprint)
        : null;
      if (existing) {
        await github(env, `/repos/${env.GITHUB_REPO}/issues/${existing.number}/comments`, {
          body: report.body,
        });
        await countOneMore(env);
        return answer(200, { url: existing.html_url, number: existing.number, duplicate: true });
      }
      const issue = await github(env, `/repos/${env.GITHUB_REPO}/issues`, {
        // The app shows the same prefix (issueTitlePrefix) in its preview.
        title: `[Report] ${report.title}`,
        body: report.body,
        labels: [label, report.kind === "auto" ? "automatic" : "manual"],
      });
      await countOneMore(env);
      return answer(201, { url: issue.html_url, number: issue.number, duplicate: false });
    } catch (e) {
      console.error(e);
      return answer(502, { error: "github unavailable" });
    }
  },
};

/** The body of [request], or null past [max] bytes, without reading on. */
async function readLimited(request: Request, max: number): Promise<string | null> {
  if (!request.body) return "";
  const reader = request.body.getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > max) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
  const all = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) {
    all.set(chunk, at);
    at += chunk.byteLength;
  }
  return new TextDecoder().decode(all);
}

/** The report in [text], or why it isn't one. */
export function parse(text: string): Report | string {
  if (text.length > maxRequest) return "too large";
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
  // Only what the app writes: not any text posted with a forged header.
  let at = -1;
  for (const section of sections) {
    const next = r.body.indexOf(section, at + 1);
    if (next <= at) return "not a report";
    at = next;
  }
  if (r.fingerprint !== undefined && !/^[0-9a-f]{8}$/.test(r.fingerprint)) {
    return "bad fingerprint";
  }
  // Only the app's own errors are grouped: a fingerprint is no key to
  // comment on any report.
  if (r.fingerprint !== undefined && r.kind !== "auto") {
    return "bad fingerprint";
  }
  const body = tagsOfTheApp(quiet(r.body));
  // The fingerprint written in the body is the one duplicates are found
  // by: it must be the one sent, and there only when one is sent.
  const written = body.match(/^<sub>Fingerprint: `fp-([0-9a-f]{8})`<\/sub>$/m)?.[1];
  if (written !== r.fingerprint) return "bad fingerprint";
  return {
    kind: r.kind,
    // One line: GitHub titles have no newlines.
    title: quiet(r.title.replace(/\s+/g, " ").trim().slice(0, maxTitle)),
    body,
    fingerprint: r.fingerprint,
  };
}

/**
 * [text] without mentions, which would notify whoever is named, and
 * without references to other issues or commits ("#12", "GH-12",
 * "owner/repo#12", "repo@sha", github.com links), which would leave a
 * public "mentioned this" on them: a zero-width space keeps them as plain
 * text. HTML entities ("&#64;", "&commat;", "&#46;" in a link) would turn
 * back into those characters, so they are broken the same way first.
 * Checked with GitHub's markdown API.
 */
export function quiet(text: string): string {
  return text
    .replace(/&(?=[#A-Za-z])/g, "&\u200b")
    .replace(/@(?=[\w-])/g, "@\u200b")
    .replace(/#(?=\d)/g, "#\u200b")
    .replace(/GH-(?=\d)/gi, (m) => `${m}\u200b`)
    .replace(/github\.com/gi, (m) => m.replace(".", "\u200b."))
    // No links or images to other sites: "://" and "www." for bare
    // addresses (also in italics, "_www._"), "](" and "]:" for markdown
    // ones, "<" for HTML tags.
    .replace(/:\/\//g, ":/\u200b/")
    .replace(/www\./gi, (m) => m.replace(".", "\u200b."))
    .replace(/\](?=[(:])/g, "]\u200b")
    .replace(/<(?!\u200b)/g, "<\u200b");
}

/** The lines of HTML the app writes, and where: after the Environment. */
const appTags = [
  /^<\u200bdetails><\u200bsummary>Page structure<\u200b\/summary>$/,
  /^<\u200b\/details>$/,
  /^<\u200bsub>Fingerprint: `fp-[0-9a-f]{8}`<\u200b\/sub>$/,
];

/**
 * [body], quieted, with back only the tags the app writes, on their own
 * lines after the last "### Environment": the user's description comes
 * before it, so it can't open a tag or a code block that folds, hides or
 * shrinks the sections of the app. Code blocks opened in the description
 * are broken too.
 */
export function tagsOfTheApp(body: string): string {
  const at = body.lastIndexOf("\n### Environment");
  if (at < 0) return body;
  const description = body
    .slice(0, at)
    // Not a fingerprint: duplicates must not be sent to a report the
    // user wrote.
    .replace(/fp-(?=[0-9a-f])/gi, "fp-\u200b")
    // Spaces on the same line only: "\s*" would scan the blank lines
    // after each line start again, in time growing with their square.
    .replace(/^([ \t]*)(`{3}|~{3})/gm, (_m, space, fence) => `${space}${fence[0]}\u200b${fence.slice(1)}`);
  const app = body
    .slice(at)
    .split("\n")
    .map((line) => (appTags.some((tag) => tag.test(line)) ? line.replaceAll("<\u200b", "<") : line))
    .join("\n");
  return description + app;
}

const todayKey = () => `count:${new Date().toISOString().slice(0, 10)}`;

/** How many reports GitHub has taken today. */
async function reportsToday(env: Env): Promise<number> {
  return Number((await env.REPORT_COUNTS.get(todayKey())) ?? "0");
}

/** Counts one more report today. Not atomic: a few more may pass when
 * many come at once. Never fails: the report is already on GitHub, and a
 * failure would make the app send it again. */
async function countOneMore(env: Env): Promise<void> {
  try {
    const count = await reportsToday(env);
    await env.REPORT_COUNTS.put(todayKey(), String(count + 1), { expirationTtl: 2 * 24 * 3600 });
  } catch (e) {
    console.error(e);
  }
}

/**
 * The open issue the Worker made with the fingerprint in its body, if any:
 * never one opened by someone else with the fingerprint copied in.
 */
async function findOpen(env: Env, fingerprint: string) {
  const q =
    `repo:${env.GITHUB_REPO} is:issue is:open label:${label} author:@me ` +
    `in:body "fp-${fingerprint}"`;
  const found = await github(env, `/search/issues?q=${encodeURIComponent(q)}&per_page=5`);
  const items = (found.items ?? []) as {
    number: number;
    html_url: string;
    labels: { name: string }[];
  }[];
  return items.find((i) => i.labels.some((l) => l.name === label)) ?? null;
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
