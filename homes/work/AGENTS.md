## Local Tools

Prefer using the following locally installed tools.

### `git gr`:

use for Gerrit change lookup, fetch, and review. Assume it only works in repositories which have a
remote that matches the pattern: `ssh://<user>@gerrit.adbgroup.pl:29418/<repo>`, repo examples:
adb_cobalt, unistack, tools. You may assume that `git gr` commands will work with CWD set to
`~/repos/unistack` when not in the context of one of those repositories.

Run `git gr api` commands sequentially across all repositories sharing the same Gerrit account.
Concurrent uncached requests can race while generating HTTP credentials and fail with "A token with
id default already exists."

#### Preferred commands

- `git gr fetch CHANGE`
- `git gr query QUERY`
- `git gr api changes/CHANGE/detail`
- `git gr api changes/CHANGE/comments`
- For review work, use `git gr fetch` for the patchset and `git gr api` for structured metadata,
  reviewer state, messages, and inline comments. Do not call raw `ssh ... gerrit ...` when
  `git gr api` can provide the same information.
- `git gr query` is for summary listings only. Do not rely on it alone for inline comments or
  detailed review state.

### `jira`

Use for Jira issue lookup and Jira metadata.

#### Example commands:

- `jira issue view ISSUE-KEY` to view an issue.

- `jira issue view ISSUE-KEY --raw` to dump an issue in json.

  For attachment downloads, obtain the URL from `fields.attachment[].content`. Existing credentials
  are available in `~/.netrc`; use `curl --netrc --location --fail --output DESTINATION URL`. Do not
  use `--location-trusted`, which can forward credentials across hosts

- `jira issue worklog add ISSUE-KEY TIME_SPENT --no-input`

#### Working recommendations:

Do not start by running `jira --help` if the task is a normal issue lookup. Use raw output when
attachment metadata, fields, links, comments, or structured parsing is needed. For worklog updates,
`jira issue worklog add` prompts for optional fields by default; use `--no-input` for
non-interactive execution. If a worklog comment is needed, pass `--comment "..."` together with
`--no-input`. If binary attachment download is needed, first check whether the raw issue data
exposes attachment URLs and whether the current authentication context is sufficient. If `jira`
cannot complete the task, say so explicitly and then use the next-best fallback.
