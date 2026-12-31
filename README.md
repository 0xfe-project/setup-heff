# setup-heff

Installs [heff](https://github.com/0xfe-project/heff) in GitHub Actions, and
the zig it builds programs with.

```yaml
- uses: actions/checkout@v7
- uses: 0xfe-project/setup-heff@v1
- run: heff build
- run: heff test
```

The version is the one `package.hf` names, `heff = "0.9.3"`, so it is said in
one place. Each release is checked against its `SHA256SUMS`.

| Input          | Default      |                                              |
| -------------- | ------------ | -------------------------------------------- |
| `version`      |              | a version to install in place of the named one |
| `package-file` | `package.hf` | where to read the version                    |
| `zig-version`  | `0.17.1`     | the zig to install                           |

The output `version` is the version installed.

It runs on Linux (x64, arm64), macOS (arm64) and Windows (x64), as far as
heff has releases for them.
