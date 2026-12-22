# Updating the upstream version

The package pins two images: Hodler's own, which its `Dockerfile` patches, and PostgreSQL.

## Determining the upstream version

### Hodler

The pin is `HODLER_IMAGE` in `Dockerfile`.

```bash
gh release view -R upliftedrockband/Hodler --json tagName -q .tagName
```

### PostgreSQL

The pin is `images.postgres.source.dockerTag` in `startos/manifest/index.ts`. Stay on major
version 16: a data directory written by one major version does not open in another.

```bash
curl -s 'https://hub.docker.com/v2/repositories/library/postgres/tags?page_size=25&name=16.' | jq -r '.results[].name'
```

## Applying the bump

Both pins are `<image>:<version>@sha256:<digest>`, and the digest is the multi-arch index's:

```bash
docker buildx imagetools inspect <image>:<version> --format '{{.Manifest.Digest}}'
```

- **Hodler:** drop the leading `v` from the release tag. The `Dockerfile` makes the web client load
  its renderer from the image instead of `www.gstatic.com`, and the build fails if upstream's
  `flutter_bootstrap.js` no longer matches. Once upstream builds the client with
  `--no-web-resources-cdn`, delete the `Dockerfile` and pin the image at
  `images.main.source.dockerTag`.
- **PostgreSQL:** use the exact `16.x-alpine` tag.
