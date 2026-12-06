# Wallpaper Engine KDE plugin - MDL parser fixes

Two bug fixes for [catsout/wallpaper-engine-kde-plugin](https://github.com/catsout/wallpaper-engine-kde-plugin)
(and its scene backend, [catsout/wallpaper-scene-renderer](https://github.com/catsout/wallpaper-scene-renderer)).

## Bug 1 - plasmashell crash loop with scene wallpapers

Some scene wallpapers store a bone *before* its parent in an MDL skeleton.
The parser asserted on that (`assert(bone.parent < i || bone.noParent())`) and
the renderer assumed bones were processed in file order.
With assertions enabled, plasmashell aborts and crash-loops
(`WPMdlParser.cpp: ... Assertion 'bone.parent < i || bone.noParent()' failed`),
so the desktop shell dies and the wallpaper never renders.

**Fix:** accept forward references and process bones in a topological order
(parents first) while keeping bone indices intact, since animation frames are
indexed by bone index.

## Bug 2 - puppet models fail to load

Some puppet MDLs (`MDLV0023`) store an extra per-vertex attribute array
(12 bytes per vertex) and an index-range table between the index buffer and
the `MDLS` skeleton section. The parser read the `MDLS` header sequentially
and ended up misaligned, logging `puppet has no bones` or
`mdl wrong bone parent index`.

**Fix:** scan forward for the `MDLS` header when it is not where expected,
and use the skeleton section's own recorded offset to jump to the `MDLA`
animation section.

## Tested environment

- CachyOS, KDE Plasma 6, Wayland, NVIDIA RTX 5060
- plasma6-wallpapers-wallpaper-engine-git 0.5.4.r108.g9e60b36

## Build (Arch-based distros)

```bash
# build dependencies
sudo pacman -S --needed base-devel cmake extra-cmake-modules vulkan-headers

./build-package.sh
sudo pacman -U plasma6-wallpapers-wallpaper-engine-git-*.pkg.tar.zst
```

Restart plasmashell afterwards:

```bash
systemctl --user restart plasma-plasmashell.service
```

## Keep the fix across updates

Package updates will overwrite the patched build. To hold it:

```
# /etc/pacman.conf
IgnorePkg = plasma6-wallpapers-wallpaper-engine-git
```

## Rollback

```bash
sudo pacman -U /var/cache/pacman/pkg/plasma6-wallpapers-wallpaper-engine-git-0.5.4.r108.g9e60b36-2-x86_64.pkg.tar.zst
```

## Upstream

The patch applies to the scene backend submodule. If you hit these bugs,
please also report them upstream so they get fixed for everyone:

- https://github.com/catsout/wallpaper-engine-kde-plugin/issues
- https://github.com/catsout/wallpaper-scene-renderer/issues
