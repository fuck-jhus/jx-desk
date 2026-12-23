Name:       jx-desk
Version:    1.5.5
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://jxnexus.net
Vendor:     JX Nexus
Requires:   gtk3 libxcb libXfixes alsa-lib libva2 gstreamer1-plugins-base
Recommends: libayatana-appindicator-gtk3 libxdo

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

%global __python %{__python3}

%install
mkdir -p %{buildroot}/usr/bin/
mkdir -p %{buildroot}/usr/share/jx-desk/
mkdir -p %{buildroot}/usr/share/jx-desk/files/
mkdir -p %{buildroot}/usr/share/icons/hicolor/256x256/apps/
mkdir -p %{buildroot}/usr/share/icons/hicolor/scalable/apps/
install -m 755 $HBB/target/release/rustdesk %{buildroot}/usr/bin/jx-desk
install $HBB/libsciter-gtk.so %{buildroot}/usr/share/jx-desk/libsciter-gtk.so
install $HBB/res/jx-desk.service %{buildroot}/usr/share/jx-desk/files/
install $HBB/res/128x128@2x.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/jx-desk.png
install $HBB/res/scalable.svg %{buildroot}/usr/share/icons/hicolor/scalable/apps/jx-desk.svg
install $HBB/res/jx-desk.desktop %{buildroot}/usr/share/jx-desk/files/
install $HBB/res/jx-desk-link.desktop %{buildroot}/usr/share/jx-desk/files/

%files
/usr/bin/jx-desk
/usr/share/jx-desk/libsciter-gtk.so
/usr/share/jx-desk/files/jx-desk.service
/usr/share/icons/hicolor/256x256/apps/jx-desk.png
/usr/share/icons/hicolor/scalable/apps/jx-desk.svg
/usr/share/jx-desk/files/jx-desk.desktop
/usr/share/jx-desk/files/jx-desk-link.desktop
/usr/share/jx-desk/files/__pycache__/*

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop jx-desk || true
  ;;
esac

%post
cp /usr/share/jx-desk/files/jx-desk.service /etc/systemd/system/jx-desk.service
cp /usr/share/jx-desk/files/jx-desk.desktop /usr/share/applications/
cp /usr/share/jx-desk/files/jx-desk-link.desktop /usr/share/applications/
systemctl daemon-reload
systemctl enable jx-desk
systemctl start jx-desk
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop jx-desk || true
    systemctl disable jx-desk || true
    rm /etc/systemd/system/jx-desk.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/share/applications/jx-desk.desktop || true
    rm /usr/share/applications/jx-desk-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
  ;;
esac
