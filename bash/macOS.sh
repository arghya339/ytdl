#!/bin/bash

# Copyright (C) 2025, Arghyadeep Mondal <github.com/arghya339>

[ -f "$ytdlJson" ] && AutoUpdatesDependencies=$(jq -r '.AutoUpdatesDependencies' "$ytdlJson" 2>/dev/null) || AutoUpdatesDependencies=true

case "$(sw_vers --productVersion)" in
  27.*) codename="GoldenGate" ;;
  26.*) codename="Tahoe" ;;
  15.*) codename="Sequoia" ;;
  14.*) codename="Sonoma" ;;
  13.*) codename="Ventura" ;;
  12.*) codename="Monterey" ;;
  11.*) codename="BigSur" ;;
  10.15*) codename="Catalina" ;;
  10.14*) codename="Mojave" ;;
  10.13*) codename="HighSierra" ;;
  10.12*) codename="Sierra" ;;
  10.11*) codename="ElCapitan" ;;
  10.10*) codename="Yosemite" ;;
  10.9*) codename="Mavericks" ;;
  10.8*) codename="MountainLion" ;;
  10.7*) codename="Lion" ;;
  10.6*) codename="SnowLeopard" ;;
esac

installPkg() {
  fileName=$(basename $dlUrl)

  echo -e "$running Downloading $fileName from $dlUrl.."
  while true; do
    curl -L --progress-bar -C - -o $HOME/Downloads/$fileName $dlUrl && break || sleep 5
  done

  echo -e "$running Installing $fileName package.."
  sudo installer -pkg ~/Downloads/$fileName -target "/Volumes/Macintosh HD" -allowUntrusted &>/dev/null && { echo "success"; rm -f ~/Downloads/$fileName; } || echo "failure"
}

installPort() {
  ghRespJson=$(curl -sL https://api.github.com/repos/macports/macports-base/releases/latest)
  if jq --version &>/dev/null; then
    dlUrl=$(jq -r --arg ew "-$codename.pkg" '.assets[] | select(.name | endswith($ew)) | .browser_download_url' <<< "$ghRespJson")
  else
    dlUrl=$(grep -o '"browser_download_url": *"[^"]*"' <<< "$ghRespJson" | sed 's/.*"\(https[^"]*\)"/\1/' | grep -- "-${codename}.pkg$")
  fi
  installPkg
}

installBrew() {
  if [ $(uname -m) == "x86_64" ]; then
    dlUrl="https://github.com/Homebrew/brew/releases/download/6.0.22/Homebrew.pkg"; installPkg
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
}

portUpdate() {
  if grep -q "^$1" <<< "$outdatedPorts"; then
    echo -e "$running Upgrading $1 ports"
    sudo port -N upgrade $1 &>/dev/null
  fi
}

portInstall() {
  if grep -q "$1" <<< "$installedPorts"; then
    portUpdate "$1"
  else
    echo -e "$running Installing $1 ports.."
    sudo port -N install $1 &>/dev/null
  fi
}

portReinstall() {
  if grep -q "$1" <<< "$installedPorts"; then
    echo -e "$running Reinstalling $1 ports.."
    sudo port -N -f install $1
  fi
}

portUninstall() {
  installedPorts=$(port installed)
  if grep -q "$1" <<< "$installedPorts"; then
    echo -e "$running Uninstalling $1 ports.."
    sudo port -N uninstall $1
  fi
}

brewUpdate() {
  local formulae=$1
  if echo "$outdatedFormulae" | grep -q "^$formulae" 2>/dev/null; then
    echo -e "$running Upgrading $formulae formulae.."
    brew upgrade "$formulae" > /dev/null 2>&1
  fi
}

brewInstall() {
  local formulae=$1
  if echo "$formulaeList" | grep -q "$formulae" 2>/dev/null; then
    brewUpdate "$formulae"
  else
    echo -e "$running Installing $formulae formulae.."
    brew install "$formulae" > /dev/null 2>&1
  fi
}

brewReinstall() {
  local formulae=$1
  if echo "$formulaeList" | grep -q "$formulae" 2>/dev/null; then
    echo -e "$running Reinstalling $formulae formulae.."
    brew reinstall "$formulae" > /dev/null 2>&1
  fi
}

brewUninstall() {
  local formulae=$1
  if echo "$formulaeList" | grep -q "$formulae" 2>/dev/null; then
    echo -e "$running Uninstalling $formulae formulae.."
    brew uninstall "$formulae" > /dev/null 2>&1
  fi
}

pkgUninstall() { grep -qE '^ca-certificates$' <<< "$1" && brewUninstall "$1" || portUninstall "$1"; }

dependencies() {
  grep -q "^yt-dlp" <<< "$outdatedFormulae" && open "https://github.com/yt-dlp/yt-dlp/releases"

  port version &>/dev/null && sudo port selfupdate &>/dev/null || installPort
  installedPorts=$(port installed 2>/dev/null); outdatedPorts=$(port outdated 2>/dev/null)
  brew --version &>/dev/null && brew update &>/dev/null || installBrew
  formulaeList=$(brew list 2>/dev/null); outdatedFormulae=$(brew outdated 2>/dev/null)

  portInstall "bash"
  portInstall "grep"
  portInstall "curl"
  portInstall "jq"
  brewInstall "ca-certificates"
  portInstall "aria2"
  
  sPy=$(port -q search python)
  lPy=$(grep -E "^python[0-9]+$" <<< "$sPy" | tail -1) #lPyTk=$(grep -E "^py[0-9]+-tkinter$" <<< "$sPy" | tail -1)
  portInstall "$lPy"
  sudo port select --set python3 "$lPy" &>/dev/null || { grep -q 'alias python3' ~/.zshrc || echo 'alias python3=/opt/local/bin/python3' >> ~/.zshrc; }
  python3 -m pip show curl-cffi &>/dev/null || python3 -m pip install curl-cffi --break-system-packages --user &>/dev/null

  portInstall "x265"
  portInstall "ffmpeg"
  portInstall "yt-dlp"

  #sN=$(port -q search node)
  #lNJs=$(grep -E "^nodejs[0-9]+" <<< "$sN" | tail -1) #lNpm=$(grep -E "^npm[0-9]+" <<< "$sN" | tail -1)
  #portInstall "$lNJs"
  nodeLtsVersion=$(curl -sL https://api.github.com/repos/nodejs/node/releases | jq -r '.[] | select(.name | test("LTS")) | .tag_name' | head -1)
  dlUrl="https://nodejs.org/dist/${nodeLtsVersion}/node-${nodeLtsVersion}.pkg"
  node -v &>/dev/null && nJsV=$(node --version)
  [ "$nodeLtsVersion" != "$nJsV" ] && { installPkg && node -v; }

  portInstall "deno"
  portInstall "libheif"
  portInstall "Imagemagick7"
  # https://github.com/aria2/aria2/issues/1920
  aria2c -q -U "User-Agent: $USER_AGENT" --header="Referer: https://one.one.one.one/" --ca-certificate="/etc/ssl/cert.pem" --async-dns=true --async-dns-server="$cloudflareIP" "https://one.one.one.one/" >/dev/null 2>&1
  # https://aria2.github.io/manual/en/html/aria2c.html#exit-status
  if [ $? -eq 28 ]; then
    [ $(uname -m) == "x86_64" ] && Arch=amd64 || Arch=arm64
    curl -L --progress-bar -C - -o $Download/aria2c-macos-$Arch.tar https://github.com/tofuliang/aria2/releases/download/20240919/aria2c-macos-$Arch.tar
    pv "$Download/aria2c-macos-$Arch.tar" | tar -xf - -C "$Download" && rm -f "$Download/aria2c-macos-$Arch.tar"
    sudo mv $Download/aria2c /usr/local/bin/aria2c
    if aria2c -v &>/dev/null; then
      aria2c -v | head -1 | awk '{print $3}'
    else
      sudo xattr -d com.apple.quarantine /usr/local/bin/aria2c && aria2c -v | head -1 | awk '{print $3}'
    fi
  fi
  rm -f index.html
}
[ $AutoUpdatesDependencies == true ] && checkInternet && dependencies