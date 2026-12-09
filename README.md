# Braids guides

User and deployment guides for Braids in Posit Assistant, built with [Quarto](https://quarto.org)
and published to GitHub Pages on every push to `main`.

## Preview

```sh
quarto preview
```

## Bundles

The [releases](https://github.com/posit-dev/braids-guide/releases) hold ready-to-deploy Posit
Connect bundles for the sync server and Braids on Connect. Build them from a
[posit-dev/assistant](https://github.com/posit-dev/assistant) checkout:

```sh
scripts/build-sync-server-bundle.sh <assistant-checkout> <version>
scripts/build-braids-connect-bundle.sh <assistant-checkout> <version>
```

Both write to `release/`.
