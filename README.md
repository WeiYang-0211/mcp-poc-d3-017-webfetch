# webfetch: SSRF protection bypass via non-canonical IPv4 notation

- **Product:** webfetch (PyPI: `webfetch-llm`) — <https://github.com/firish/webfetch>
- **Affected:** 0.1.3 (PyPI: <https://pypi.org/project/webfetch-llm/0.1.3/>)
- **Class:** Server-Side Request Forgery (CWE-918)
- **Suggested CVSS 3.1:** `AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N` (6.5)
- **Status:** no public advisory yet
- **Runnable PoC:** [poc.py](poc.py) ([output](output.txt))

## Summary

webfetch validates URLs with `ipaddress` to block private addresses, but the
non-canonical IPv4 form `127.1` is not recognized as an IP literal. It is
treated as a hostname, resolved by glibc to `127.0.0.1`, and fetched.

## Root cause

`_is_public_http_url()` in `webfetch/tool.py` tries to parse the host as an IP
address; when parsing fails it treats the value as a hostname and allows it.
The URL is then fetched with `trafilatura.fetch_url()` (`webfetch/fetch/html.py:177`)
or `requests.get()` (`webfetch/fetch/html.py:184`).

## Reproduction

1. Start a local HTTP listener on `127.0.0.1:8000`.
2. Call tool `fetch_url`:

```json
{"url":"http://127.1:8000/x"}
```

3. Observe: the listener receives the request from the MCP server process.

A hostname that resolves to loopback (e.g. `localtest.me`) also passes the check
and reaches `127.0.0.1`; this was verified as well.

## Impact

SSRF — the server can be made to request loopback addresses and return the
response body to the caller. Depending on the deployment this can reach local
admin interfaces.

## Suggested fix

Resolve the hostname first, then check every resolved address against
private/reserved ranges; reject non-canonical IP forms instead of falling back
to "hostname".

