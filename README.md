# HTTPWall Gentoo overlay

`net-misc/httpwall-bin`: the HTTPWall script (the static release build, amd64 and arm64) with its OpenRC and
systemd services.

```sh
eselect repository add httpwall git https://github.com/httpwall/gentoo-overlay.git
emaint sync -r httpwall
mkdir -p /etc/portage/package.license /etc/portage/package.accept_keywords
echo 'net-misc/httpwall-bin HTTPWall-Freeware' > /etc/portage/package.license/httpwall
echo 'net-misc/httpwall-bin ~amd64 ~arm64' > /etc/portage/package.accept_keywords/httpwall
emerge net-misc/httpwall-bin
```

The script is freeware under its EULA (`licenses/HTTPWall-Freeware`).
