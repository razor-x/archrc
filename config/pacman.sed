# Disable debug packages in makepkg.conf.
/^OPTIONS=/s/ debug / !debug /

s|^#IgnorePkg   =$|IgnorePkg    = ttf-ms-win11|

# Keep pacman from overwriting the mirrorlist managed by reflector.
s|^#NoExtract   =$|NoExtract   = etc/pacman.d/mirrorlist|
