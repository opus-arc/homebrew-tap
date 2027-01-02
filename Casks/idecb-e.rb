cask "idecb-e" do
  version "0.1.0"
  sha256 "303d4f68afaf62dfce889501d8386a02b1ef4440b77a73967002286de0c516bb"

  url "https://github.com/opus-arc/idecb_e/releases/download/v#{version}/idecb_e-#{version}.zip"
  name "idecb_e"
  desc "Write CLion event callbacks in C++"
  homepage "https://github.com/opus-arc/idecb_e"

  install_plugin = <<~'BASH'
    set -eu
    stage=$1
    jar="$stage/idecb_e/lib/idecb_e.jar"
    test -s "$jar"
    list="$HOME/.config/idecb_e/plugins"
    targets=()

    add_profile() {
      local name=${1##*/} year minor
      [[ $name =~ ^CLion([0-9]{4})\.([0-9]+)(\.([0-9]+))?$ ]] || return 0
      year=${BASH_REMATCH[1]}
      minor=${BASH_REMATCH[2]}
      (( year > 2025 || (year == 2025 && minor >= 2) )) || return 0
      targets+=("$base/$name$suffix")
    }

    if [[ -f "$list" ]]; then
      while IFS= read -r dir || [[ -n "$dir" ]]; do
        [[ -n "$dir" ]] || continue
        [[ "$dir" == /* && "$dir" != / ]] || { echo "Expected an absolute plugins path in $list" >&2; exit 1; }
        targets+=("$dir")
      done < "$list"
    else
      if [[ $(uname -s) == Darwin ]]; then
        base="$HOME/Library/Application Support/JetBrains"
        suffix=/plugins
        for app in /Applications/CLion*.app "$HOME"/Applications/CLion*.app; do
          info="$app/Contents/Resources/product-info.json"
          [[ -f "$info" ]] || continue
          profile=$(/usr/bin/plutil -extract dataDirectoryName raw -o - "$info" 2>/dev/null) || continue
          add_profile "$profile"
        done
        profiles="$base"
      else
        base="${XDG_DATA_HOME:-$HOME/.local/share}/JetBrains"
        suffix=
        profiles="${XDG_CONFIG_HOME:-$HOME/.config}/JetBrains"
      fi
      for dir in "$profiles"/CLion*; do
        [[ -d "$dir" ]] && add_profile "$dir"
      done
    fi

    if (( ${#targets[@]} == 0 )); then
      echo "Open CLion 2025.2+ once or list absolute plugin directories in $list." >&2
      exit 1
    fi
    count=0
    for dir in "${targets[@]}"; do
      dest="$dir/idecb_e"
      if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ -f "$stage/targets" ]] && grep -Fxq -- "$dest" "$stage/targets"; then continue; fi
        echo "Preserving existing plugin: $dest" >&2
        continue
      fi
      mkdir -p "$dir"
      mkdir "$dest"
      printf '%s\n' "$dest" >> "$stage/targets"
      mkdir "$dest/lib"
      cp "$jar" "$dest/lib/idecb_e.jar"
      printf '%s\n' "$stage" > "$dest/.idecb-e-homebrew"
      echo "Installed: $dest"
      count=$((count+1))
    done
    if (( count == 0 )); then
      echo "Remove the manual idecb_e installation in CLion before using Homebrew." >&2
      exit 1
    fi
  BASH

  remove_plugin = <<~'BASH'
    set -eu
    stage=$1
    [[ -f "$stage/targets" ]] || exit 0
    while IFS= read -r dest; do
      [[ "$dest" == /*/idecb_e && ! -L "$dest" && ! -L "$dest/lib" ]] || continue
      marker="$dest/.idecb-e-homebrew"
      [[ -f "$marker" && ! -L "$marker" && $(cat "$marker") == "$stage" ]] || continue
      file="$dest/lib/idecb_e.jar"
      if [[ -L "$file" ]] || ! cmp -s "$stage/idecb_e/lib/idecb_e.jar" "$file"; then
        echo "Preserving changed plugin: $dest" >&2
        continue
      fi
      rm -f "$file" "$marker"
      rmdir "$dest/lib" "$dest" 2>/dev/null || true
    done < "$stage/targets"
  BASH

  installer script: {
    executable: "/bin/bash",
    args:       ["-c", install_plugin, "idecb-e", staged_path.to_s],
    sudo:       false,
  }

  uninstall script: {
    executable: "/bin/bash",
    args:       ["-c", remove_plugin, "idecb-e", staged_path.to_s],
    sudo:       false,
  }

  caveats <<~EOS
    Restart CLion and choose Tools > idecb_e > Enable for Project in a trusted project.
    Accept the optional indexing target and reload CMake.
    After adding a CLion profile, run brew reinstall --cask opus-arc/tap/idecb-e.
  EOS
end
