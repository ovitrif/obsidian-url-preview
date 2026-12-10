#!/bin/zsh
# Deploy the built plugin to Ovi's Obsidian (files only, no input to his app) and to the aivm test VM, reload it in the VM,
# and fail when the two installs differ. Live UI checks run in the VM. Prerequisites (once per boot): `tart run aivm
# --no-graphics`, `ssh aivm ~/bin/obs-restart.sh`, and a tunnel `ssh -N -L 19222:127.0.0.1:9222 aivm` (Arc's
# `scripts/vm-eval.mjs` talks to it).
set -euo pipefail
root=${0:A:h:h}
files=("$root/main.js" "$root/manifest.json" "$root/styles.css")
cp "${files[@]}" "$HOME/vault/.obsidian/plugins/url-preview/"
rsync -a "${files[@]}" aivm:vault/.obsidian/plugins/url-preview/
node "$root/../obsidian-arc/scripts/vm-eval.mjs" '(async()=>{await app.plugins.disablePlugin("url-preview");await app.plugins.enablePlugin("url-preview");return "reloaded"})()' >/dev/null
mac=$(md5 -q "$HOME/vault/.obsidian/plugins/url-preview/main.js"); vm=$(ssh -o BatchMode=yes aivm 'md5 -q ~/vault/.obsidian/plugins/url-preview/main.js')
[[ "$mac" == "$vm" ]] && echo "in sync: mac and aivm main.js $mac" || { echo "OUT OF SYNC: mac $mac aivm $vm"; exit 1; }
