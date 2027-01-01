#!/usr/bin/env bash
# Show what takes up space in the running system. Run through `make size`.
#
# usage: size.sh [lines]
set -euo pipefail

lines=${1:-20}
case $lines in ('' | *[!0-9]*) echo "usage: size.sh [lines]" >&2; exit 1 ;; esac

nix=(nix --extra-experimental-features "nix-command flakes")

# The profile of home-manager, inside of NixOS and nix-darwin or on its own.
profile=
for p in "/etc/profiles/per-user/$(id -un)" "$HOME/.local/state/nix/profiles/profile" "$HOME/.nix-profile"; do
  if [ -e "$p" ]; then
    profile=$p
    break
  fi
done
system=/run/current-system
[ -e "$system" ] || system=$profile
[ -n "$system" ] || { echo "size: no system or profile found" >&2; exit 1; }

# "<path> <bytes>" lines, largest first, with readable sizes and without hashes.
# awk reads everything, head would end the pipe early and fail with pipefail.
top() {
  sort -rnk2 | awk -v lines="$lines" '
    NR <= lines {
      name = $1
      sub(/^\/nix\/store\/[a-z0-9]+-/, "", name)
      if ($2 >= 2^30) printf "%7.1f GB  %s\n", $2 / 2^30, name
      else printf "%7.0f MB  %s\n", $2 / 2^20, name
    }'
}

echo "Total of $system"
"${nix[@]}" path-info -S "$system" | top

echo
echo "Largest files and programs, without what they depend on"
"${nix[@]}" path-info -rs "$system" | top

# The packages are what the "home-manager-path" in the profile refers to.
packages=
if [ -n "$profile" ]; then
  path=$(nix-store -qR "$profile" | grep -- '-home-manager-path$' || true)
  [ -z "$path" ] || packages=$(nix-store -q --references "$path" | grep -vxF "$path" || true)
fi
if [ -n "$packages" ]; then
  echo
  echo "Packages of home-manager, by what removing them alone would free"
  printf '%10s  %10s\n' "frees" "with deps"
  # Word splitting is wanted, one argument for each path.
  # shellcheck disable=SC2086
  {
    "${nix[@]}" path-info -rs "$system" | awk '{ print "size", $1, $2 }'
    "${nix[@]}" path-info -S $packages | awk '{ print "package", $1, $2 }'
    # Lines like: "<dependency>" -> "<user>" [color = ...];
    nix-store -q --graph "$system" | awk -F'"' '/->/ { print "edge", "/nix/store/" $4, "/nix/store/" $2 }'
  } | awk -v root="$(readlink -f "$system")" '
    $1 == "size" { size[$2] = $3; all += $3 }
    $1 == "package" { total[$2] = $3 }
    $1 == "edge" && $2 != $3 { deps[$2] = deps[$2] " " $3 }
    # Size of what the system still needs when home-manager does not list skip,
    # neither as a package nor as an application of macOS.
    function needed(skip,    queue, seen, head, tail, node, list, n, i, sum) {
      queue[tail++] = root
      seen[root] = 1
      while (head < tail) {
        node = queue[head++]
        sum += size[node]
        n = split(deps[node], list, " ")
        for (i = 1; i <= n; i++) {
          if (list[i] in seen || (list[i] == skip && node ~ /-home-manager-(path|applications)$/)) continue
          seen[list[i]] = 1
          queue[tail++] = list[i]
        }
      }
      return sum
    }
    END { for (p in total) printf "%.0f %.0f %s\n", all - needed(p), total[p], p }
  ' | sort -rn | awk -v lines="$lines" '
    function readable(bytes) {
      return bytes >= 2^30 ? sprintf("%.1f GB", bytes / 2^30) : sprintf("%.0f MB", bytes / 2^20)
    }
    NR <= lines {
      sub(/^\/nix\/store\/[a-z0-9]+-/, "", $3)
      printf "%10s  %10s  %s\n", readable($1), readable($2), $3
    }'
  echo "(packages that share something free more when they are removed together)"
fi

echo
echo "To look around: nix run nixpkgs#nix-tree -- $system"
