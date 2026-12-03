# Rathole client apps for Home Assistant

A Home Assistant app (add-on) repository with one app:

| App | Description |
|---|---|
| [Rathole client](rathole_client) | Encrypted tunnel from Home Assistant to your own [rathole](https://github.com/rathole-org/rathole) server |

Supported hardware: Intel/AMD 64-bit (`amd64`).

## Add this repository

1. In Home Assistant, open **Settings > Apps** (**Add-ons** on older versions) and choose **Install app** to open the store.
2. Open the top-right menu and choose **Repositories**.
3. Paste the URL of this repository and select **Add**.
4. Find **Rathole client** in the store, install it, and follow its **Documentation** tab.

Do not commit tokens, keys or `client.toml` files to this repository. Enter them in the app's **Configuration** tab.

## Automatic rathole updates

The [Update rathole](.github/workflows/update-rathole.yml) workflow checks daily for a new [rathole release](https://github.com/rathole-org/rathole/releases). When it finds one, it opens a pull request that changes `RATHOLE_VERSION` and `RATHOLE_SHA256` in the `Dockerfile`, raises the app's patch version and adds a `CHANGELOG.md` entry. Home Assistant offers the update once you merge it. You can also run the workflow from the **Actions** tab.

rathole publishes no checksums, so the workflow computes the SHA256 from the file it downloads. Check that the release looks genuine before merging.

For the pull request to be created, allow it once in the repository settings: **Settings > Actions > General > Workflow permissions**, select **Read and write permissions** and **Allow GitHub Actions to create and approve pull requests**.

To update by hand, run `bash .github/scripts/update-rathole.sh` from the repository root.

## Credits

The app's icon and logo use the mascot of [Tinyauth](https://github.com/tinyauthapp/tinyauth), taken from its `assets` folder. This project is not affiliated with Tinyauth. The mascot is based on the Go gopher, designed by Renée French and licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
