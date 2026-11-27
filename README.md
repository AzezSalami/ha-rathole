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

## Credits

The app's icon and logo use the mascot of [Tinyauth](https://github.com/tinyauthapp/tinyauth), taken from its `assets` folder. This project is not affiliated with Tinyauth. The mascot is based on the Go gopher, designed by Renée French and licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
