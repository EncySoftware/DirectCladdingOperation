# Smoke

`cladding.ps1` checks the published extension the way a customer meets it, in a clean Windows Sandbox with the night
ENCY:

1. the store installs Direct cladding from its link, the smart hint pictures in `SmartHintImages`;
2. after a restart ENCY offers the operation;
3. the Direct cladding operation of `examples/Example2.stcp`, downloaded at a pinned commit, calculates a toolpath.

It runs only under the ENCY Extension Store's smoke runner, which brings ENCY, its licence, a test account and the
store to install from:

```
python smokes/sandbox/sandbox_run.py cladding --scenarios <this repository>/smoke --timeout 60
```

The runner takes this folder only as a clean checkout of a commit pushed to this repository: a pull request's branch
does not run beside the test account. The script names no host, account or machine; keep it that way.
