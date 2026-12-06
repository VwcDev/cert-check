# cert-check

SSL certificate expiry for your domains: days left, issuer, trust and name errors. Exit code for scheduled checks.

Connects to each domain and shows when its TLS certificate expires, who issued it, and whether it is trusted for that name. Yellow when it expires within 21 days (or `--warn N`), red when it is expired, untrusted or for the wrong host name.

## Usage

```
cert-check example.com
cert-check mysite.com api.mysite.com panel.mysite.com:8443 --warn 30
```

## Notes

- Exit code 1 if any domain needs attention. Put it in Task Scheduler and never get surprised by an expired certificate again.
- Custom ports work with `host:port`.

## Install

Download `cert-check.cmd` (or clone the repo) and run it from a terminal. Put it in a folder that is on your PATH to call it from anywhere. Windows 10 and 11, nothing else to install.

---

Part of a set of small Windows tools. More on [my profile](https://github.com/VwcDev). MIT licensed.
