# os-syslog-https

OPNsense plugin that sends the system logs as JSON lines over HTTPS, for example
to [VictoriaLogs](https://docs.victoriametrics.com/victorialogs/), instead of
the syslog protocol. The connection is encrypted, the server's certificate is
verified, and a token can be used to log in.

It adds one destination to the syslog-ng that OPNsense already runs. Local logs
and the targets under System > Settings > Logging stay as they are. While the
server can't be reached, up to 64 MB of messages are kept and sent later.

This is not an official OPNsense plugin. Tested with OPNsense 26.7.

## Install

1. On the [releases page](../../releases/latest), copy the link to the `.pkg`
   file.
2. Open a shell on the firewall as root: on the console or over SSH, choose `8`
   in the menu. SSH can be enabled under System > Settings > Administration.
3. Download and install the package:

   ```
   cd /tmp
   fetch <link to the .pkg file>
   pkg add os-syslog-https-*.pkg
   ```

4. Reload the web interface. The settings are under
   **System > Settings > Logging (HTTPS)**.

If the firewall can't download the file, for example because this repository is
private, download it on your computer and copy it over:

    scp os-syslog-https-*.pkg root@<firewall>:/tmp/

## Set up

| Field | Value |
|---|---|
| Enabled | on |
| URL | for VictoriaLogs `https://<server>/insert/jsonline?_stream_fields=hostname,app_name&_msg_field=message&_time_field=timestamp` |
| Token | sent as `Authorization: Bearer <token>`; leave it empty if the server needs none |
| Applications, Levels | leave them empty to send everything |

**Save and test** saves the settings, sends one message with the `app_name`
`syslog_https`, and shows whether the server accepted it. **Apply** saves the
settings and activates them right away; otherwise they take effect when syslog-ng
next restarts.

- **Certificate errors:** if the server uses your own CA, import the CA under
  System > Trust > Authorities.
- **Errors while sending** are in System > Log Files > General, from `syslog-ng`.
- **The token** is stored in OPNsense's configuration, and so in its backups.
  Use one that can only write logs.
- **High Availability:** install the plugin on both firewalls and select "System
  logging (HTTPS)" under System > High Availability > Settings.

Any server works that accepts one JSON object per line, with these fields:

```json
{"timestamp":"2026-01-31T12:00:00.123+00:00","hostname":"fw.example.com","app_name":"sshd","proc_id":"4711","facility":"auth","severity":"info","message":"..."}
```

## In OPNsense's plugin list

System > Firmware > Plugins shows this plugin, but treats it differently from one
installed there, because it doesn't come from a package repository:

- **"Sorry, plugin details are currently not available":** OPNsense reads the
  details only from package repositories, not from the installed package, so the
  plugin can't provide them. In a shell, `pkg info os-syslog-https` shows them;
  the text is also in [pkg-descr](pkg-descr).
- **"misconfigured":** the plugin isn't in OPNsense's own list of plugins, because
  `pkg add` doesn't enter it there. It works anyway.
- **"orphaned":** it is in that list, but no repository offers it.

## Update and remove

OPNsense doesn't update this plugin. To install a newer version, download it as
above, then run:

    pkg add -f os-syslog-https-*.pkg

After a major OPNsense upgrade, check that the plugin is still there and use
**Save and test**. To remove the plugin, run `pkg delete os-syslog-https`; its
settings stay in OPNsense's configuration.

## Development

Every push and pull request builds the package on GitHub; it is attached to the
workflow run as `package`. To publish a release, raise `PLUGIN_VERSION` in the
`Makefile`, describe the change in `pkg-descr`, commit, and push a matching tag:

    git tag v1.1
    git push origin main v1.1

To build it yourself, run `.github/freebsd-build.sh` on Linux; it starts a
FreeBSD VM for the build, as the workflow does. On FreeBSD, run
`.github/build.sh` as root. Don't build on a firewall in use: installing the
build tools can upgrade single packages and break others.

Dependabot updates the actions, but not the FreeBSD version in
`.github/freebsd-build.sh` and the OPNsense branch in `.github/build.sh`.
