# HTTPWall for the Gentoo overlay (net-misc/httpwall-bin).
EAPI=8

inherit systemd

DESCRIPTION="HTTPWall L7 protection script: WAF, bot checks, flood defense"
HOMEPAGE="https://httpwall.com/"
SRC_URI="
	amd64? ( https://get.httpwall.com/releases/${PV}/httpwall-${PV}-linux-amd64.tar.gz )
	arm64? ( https://get.httpwall.com/releases/${PV}/httpwall-${PV}-linux-arm64.tar.gz )
"
S="${WORKDIR}"
LICENSE="HTTPWall-Freeware"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
RESTRICT="strip"
RDEPEND="acct-user/httpwall acct-group/httpwall acct-group/httpwall-admin"
QA_PREBUILT="usr/lib/httpwall/bin/*"

src_install() {
	local dir
	dir=$(echo httpwall-${PV}-linux-*)
	insinto /usr/lib/httpwall
	doins -r "${dir}"/usr/lib/httpwall/.
	fperms 0755 /usr/lib/httpwall/bin/httpwall /usr/lib/httpwall/bin/httpwall-firewall /usr/lib/httpwall/upgrade-hook
	dosym ../lib/httpwall/bin/httpwall /usr/bin/httpwall
	# The UDP buffer caps of HTTP/3 at boot, the first sysctl file read (any other setting wins).
	insinto /usr/lib/sysctl.d
	doins "${dir}"/usr/lib/sysctl.d/00-httpwall.conf
	dodoc -r "${dir}"/usr/share/doc/httpwall/.
	systemd_dounit "${dir}"/service/systemd/httpwall.service "${dir}"/service/systemd/httpwall-firewall.service
	newinitd "${dir}"/service/openrc/httpwall httpwall
	newinitd "${dir}"/service/openrc/httpwall-firewall httpwall-firewall
	keepdir /var/lib/httpwall /var/log/httpwall
	fowners httpwall:httpwall /var/lib/httpwall /var/log/httpwall
}

pkg_postinst() {
	if [[ ! -e "${EROOT}"/etc/httpwall/httpwall.toml ]]; then
		install -d -m 0750 -g httpwall "${EROOT}"/etc/httpwall
		install -m 0640 -g httpwall "${EROOT}"/usr/lib/httpwall/httpwall.toml.default "${EROOT}"/etc/httpwall/httpwall.toml
		elog "Wrote /etc/httpwall/httpwall.toml: no site yet, so no port is taken."
	fi
	# The running UDP buffer caps, raised when lower (never on another root).
	if [[ -z ${ROOT} || ${ROOT} == / ]]; then
		. "${EROOT}"/usr/lib/httpwall/package-functions.sh
		hw_udp_buffers
	fi
}
