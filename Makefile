PLUGIN_NAME=		syslog-https
PLUGIN_VERSION=		1.1
PLUGIN_COMMENT=		Send system logs as JSON over HTTPS
PLUGIN_WWW=		https://github.com/Klaas-/os-syslog-https
PLUGIN_NO_ABI=		yes
# The plugin tree builds "-devel" packages on its master branch; not here.
PLUGIN_DEVEL=

# "opnsense-code plugins" puts the plugin tree with the build framework here.
PLUGINSDIR?=		/usr/plugins

.include "${PLUGINSDIR}/Mk/plugins.mk"
