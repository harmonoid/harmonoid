Name:       harmonoid
Version:    0.3.44
Release:    1
Summary:    Beautiful music player for desktop & mobile
License:    EULA
Requires:   alsa-lib >= 1.0.27, glibc >= 2.35, libgcc, pulseaudio-libs >= 0.99.4, xdg-desktop-portal
Recommends: xdg-desktop-portal-gtk
AutoReqProv: no

%define __os_install_post %{nil}

%description
Beautiful music player for desktop & mobile

%prep
# no source

%build
# no source

%install
export DONT_STRIP=1
mkdir -p %{buildroot}
cp -rf linux/debian/usr/ %{buildroot}

%files
FILES_HERE

%changelog
# no changelog
