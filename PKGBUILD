# Maintainer: local build with the bone-order / MDLS alignment fixes
# Fixes scene wallpapers whose mdl stores a child bone before its parent
# (aborted plasmashell) and puppet mdls with extra sections before MDLS.
pkgname=plasma6-wallpapers-wallpaper-engine-git
pkgver=0.5.4.r108.g9e60b36
pkgrel=4
pkgdesc="A simple kde wallpaper plugin integrating wallpaper engine (with mdl parser fixes)"
arch=(x86_64)
url="https://github.com/catsout/wallpaper-engine-kde-plugin"
license=(GPL-2.0-only)
depends=(gcc-libs glibc kcmutils kirigami libglvnd libplasma lz4 qt6-base
         vulkan-icd-loader kdeclarative plasma-workspace plasma5support python
         python-websockets qt6-5compat qt6-declarative qt6-multimedia
         qt6-webchannel qt6-webengine qt6-websockets gst-libav)
makedepends=(cmake extra-cmake-modules vulkan-headers)
optdepends=('mpv: alternative video backend')
provides=(plasma6-wallpapers-wallpaper-engine)
conflicts=(plasma6-wallpapers-wallpaper-engine)
source=("wallpaper-engine-kde-plugin-${pkgver}.tar.gz")
sha256sums=(SKIP)

build() {
  cmake -S "$srcdir/wallpaper-engine-kde-plugin" -B "$srcdir/build" \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr
  cmake --build "$srcdir/build" -j"$(nproc)"
}

package() {
  DESTDIR="$pkgdir" cmake --install "$srcdir/build"
}
