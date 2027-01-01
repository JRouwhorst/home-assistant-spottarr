# Spottarr

This app runs [Spottarr](https://github.com/Spottarr/Spottarr). It collects Spotnet messages (spots) from your Usenet provider and makes them searchable for Prowlarr, Sonarr and Radarr. Spottarr does not download anything itself: you also need a Usenet subscription and a download program such as SABnzbd. Use it only for content that you are allowed to download.

## Getting started

1. On the **Configuration** tab, enter the server, username and password of your Usenet provider.
2. Choose **History in days** now. A higher number later does not add older spots.
3. Make up an **API key** and enter it, then save. Home Assistant may hide empty options. Turn on **Show unused optional configuration options** to see them.
4. Start the app and choose **Open Web UI**. The page shows how many spots have been collected. It loads a small script from the internet, so the number stays empty if your browser cannot reach `unpkg.com`.

Spottarr looks for new spots every five minutes, except between 00:00 and 01:00 and between 02:00 and 03:00. The first round collects the whole history you chose, from old to new, and can take a long time. You can already search while it runs, but the newest spots come last.

**Never expose the port to the internet.** The API key only protects searching. Anyone who can reach the port can request NZB files without a key.

## Connect Prowlarr

1. Go to **Indexers > Add Indexer** and choose **Generic Newznab**.
2. Set **Url** to `http://HOME-ASSISTANT-IP:8383/newznab`. If there is an **API Path** field, leave it at `/api`.
3. Enter the API key you made up.
4. Choose **Test** and then **Save**.

Prowlarr passes the indexer on to the Sonarr and Radarr that are connected to it. Without Prowlarr, add a **Newznab** indexer in Sonarr or Radarr with the same address and key.

The test fails as long as Spottarr has no spots, with **Query successful, but no results were returned from your indexer**. Wait until the first batch has been collected and the number on the web page is higher than zero, then test again.

## Options

| Option | Description |
|---|---|
| `usenet_hostname` | Server of your Usenet provider, for example `news.eweka.nl`. |
| `usenet_port` | Usually `563` with encryption and `119` without. The default is `563`. |
| `usenet_tls` | Encrypts the connection. The default is on. |
| `usenet_username` | Username of your Usenet subscription. |
| `usenet_password` | Password of your Usenet subscription. |
| `usenet_connections` | Number of connections Spottarr may use. The default is `8`. Your download program shares the same maximum. |
| `history_days` | How many days of spots are collected and kept. The default is `365`. Older spots are removed every night. |
| `import_batch_size` | Spots per batch. The default is `10000`. Lower it if your system runs out of memory. |
| `import_adult_content` | Also collects adult spots. The default is off. |
| `api_key` | Key for searching. Without one, everyone on your network can search. |
| `admin_api_key` | Turns on the [maintenance API](https://github.com/Spottarr/Spottarr#maintenance-api) with this key. |
| `log_level` | `Debug`, `Information`, `Warning` or `Error`. The default is `Information`. |

You can change the port under **Network** on the same tab.

## Backups and updates

The database is left out of Home Assistant backups, because Spottarr can collect the spots again. Your settings are included. After you restore a backup, Spottarr starts collecting from the beginning.

An update of Spottarr can change the database. This can take more than an hour with a large database, and the app does not respond during that time. Do not stop it. The **Log** tab shows when it is finished.

To collect more history later, uninstall the app, install it again and choose the new number before you start it. Write down your settings first.

## Troubleshooting

| Issue | What to check |
|---|---|
| The app does not start | Fill in the Usenet server, username and password. |
| No spots after ten minutes | Open the **Log** tab and look for messages about the spot group. Check the server, port, username and password. |
| Your provider reports too many connections | Lower `usenet_connections`, or the number of connections in your download program. |
| Prowlarr reports incorrect user credentials | The API key in Prowlarr differs from the one on the **Configuration** tab. |
| The Prowlarr test returns no results | Spottarr has not finished its first batch yet. Wait and test again. |
| The port is already in use | Choose another port under **Network**. Use the new port in Prowlarr too. |
| Something else goes wrong | The cause may be in Spottarr. See the [Spottarr issues](https://github.com/Spottarr/Spottarr/issues). |

Remove passwords, keys and addresses from a log before you [report an issue](https://github.com/JRouwhorst/home-assistant-spottarr/issues).
