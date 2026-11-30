---
name: browser-use
description: Use when operating a browser. Covers sign-in handoffs, scoped page reads, and tab cleanup.
---

# Browser Use

- When sign-in blocks progress, leave the sign-in tab open, tell the user what to do, and end the turn. Resume after they confirm.
- Read each relevant page state once with a scoped snapshot or extraction. Reuse the extracted data for comparisons.
- When browser work is complete, close tabs you opened that are no longer needed and release Firefox with `close_firefox_session`.
