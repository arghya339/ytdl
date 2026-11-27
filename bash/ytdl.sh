#!/usr/bin/env bash

# Copyright (C) 2025, Arghyadeep Mondal <github.com/arghya339>

shopt -s extglob

good="\033[92;1m[✔]\033[0m"
bad="\033[91;1m[✘]\033[0m"
info="\033[94;1m[i]\033[0m"
running="\033[37;1m[~]\033[0m"
notice="\033[93;1m[!]\033[0m"
question="\033[93;1m[?]\033[0m"

DarkRed='\033[31m'
Red='\033[38;5;196m'
Orange='\033[38;5;202m'
TrueOrange='\033[38;2;255;165;0m'
Yellow='\033[33m'
Green='\033[32m'
Blue='\033[34m'
TrueBlue='\033[38;5;021m'
Indigo='\033[38;5;54m'
TrueIndigo='\033[38;2;75;0;130m'
Violet='\033[38;5;93m'
TrueViolet='\033[38;2;138;43;226m'
DarkMagenta='\033[35m'
Magenta='\033[38;2;255;0;255m'
DarkCyan='\033[36m'
Cyan='\033[38;2;0;255;255m'
DarkWhite='\033[37m'
White='\033[97m'
whiteBG="\e[47m\e[30m"
Reset='\033[0m'

checkInternet() {
  if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
    return
  else
    echo -e "$bad ${Red}No Internet Connection available!${Reset}"
    return 1
  fi
}

isMacOS=false; isAndroid=false; isFedora=false
if [[ "$(uname)" == "Darwin" ]]; then
  isMacOS=true; scripts=(macOS)
elif [[ -d "/sdcard" ]] && [[ -d "/system" ]]; then
  isAndroid=true; scripts=(Termux)
elif [[ -f "/etc/os-release" ]]; then
  if grep -qi "fedora" /etc/os-release 2>/dev/null; then
    isFedora=true; scripts=(Fedora)
  fi
fi
scripts+=(managePlaylistItems Tools fileSelector menu confirmPrompt)

read rows cols < <(stty size)
ytdl="$HOME/.ytdl"
ytdlJson="$ytdl/ytdl.json"
fullScriptPath=$(realpath "$0")
if [ $isAndroid == true ]; then
  Music="/sdcard/Music/ytdl"
  Movies="/sdcard/Movies/ytdl"
  Pictures="/sdcard/Pictures/ytdl"
else
  Music="$HOME/Music/ytdl"
  Movies="$HOME/Movies/ytdl"
  Pictures="$HOME/Pictures/ytdl"
fi
mkdir -p "$ytdl" "$Music" "$Movies" "$Pictures"
eButtons=("<Select>" "<Exit>")
bButtons=("<Select>" "<Back>")
ynButtons=("<Yes>" "<No>")
tfButtons=("<true>" "<false>")
buttonsSymbol="➤"; symbol0="[ ]"; symbol1="[*]"
#[ $isMacOS == true ] && cert="--ca-certificate=/etc/ssl/cert.pem" || cert=

run() {
  if [ $isAndroid == true ]; then
    [ ! -f "$PREFIX/bin/ytdl" ] && ln -s ~/.ytdl.sh $PREFIX/bin/ytdl
  elif [ $isMacOS == true ]; then
    [ ! -f "/usr/local/bin/ytdl" ] && ln -s $HOME/.ytdl.sh /usr/local/bin/ytdl
  else
    [ ! -f "/usr/local/bin/ytdl" ] && sudo ln -s $HOME/.ytdl.sh /usr/local/bin/ytdl
  fi
  [ ! -x $HOME/.ytdl.sh ] && chmod +x $HOME/.ytdl.sh
  
  for ((c=0; c<${#scripts[@]}; c++)); do
    source $ytdl/${scripts[c]}.sh
  done
}

[ -f "$ytdl/.version" ] && localVersion=$(cat "$ytdl/.version") || localVersion=
checkInternet &>/dev/null && remoteVersion=$(curl -sL "https://raw.githubusercontent.com/arghya339/ytdl/refs/heads/main/bash/.version") || remoteVersion="$localVersion"
updates() {
  curl -sL -o "$ytdl/.version" "https://raw.githubusercontent.com/arghya339/ytdl/refs/heads/main/bash/.version"
  #curl -sL -o "$ytdl/CHANGELOG.md" "https://raw.githubusercontent.com/arghya339/ytdl/refs/heads/main/bash/CHANGELOG.md"
  curl -sL -o "$HOME/.ytdl.sh" "https://raw.githubusercontent.com/arghya339/ytdl/refs/heads/main/bash/ytdl.sh"
  if [ $isAndroid == true ]; then
    [ ! -f "$PREFIX/bin/ytdl" ] && ln -s ~/.ytdl.sh $PREFIX/bin/ytdl
  elif [ $isMacOS == true ]; then
    [ ! -f "/usr/local/bin/ytdl" ] && ln -s $HOME/.ytdl.sh /usr/local/bin/ytdl
  else
    [ ! -f "/usr/local/bin/ytdl" ] && sudo ln -s $HOME/.ytdl.sh /usr/local/bin/ytdl
  fi
  [ ! -x $HOME/.ytdl.sh ] && chmod +x $HOME/.ytdl.sh
  for ((c=0; c<${#scripts[@]}; c++)); do
    if [ $c -le 3 ]; then
      curl -sL -o "$ytdl/${scripts[c]}.sh" "https://raw.githubusercontent.com/arghya339/ytdl/refs/heads/main/bash/${scripts[c]}.sh"
    else
      curl -sL -o "$ytdl/${scripts[c]}.sh" "https://raw.githubusercontent.com/arghya339/Simplify/refs/heads/next/bash/${scripts[c]}.sh"
    fi
    source $ytdl/${scripts[c]}.sh
  done
}
[ -f "$ytdlJson" ] && AutoUpdatesScript=$(jq -r '.AutoUpdatesScript' "$ytdlJson" 2>/dev/null) || AutoUpdatesScript=true
if [ $AutoUpdatesScript == true ]; then
  [ "$remoteVersion" != "$localVersion" ] && { checkInternet && updates && localVersion="$remoteVersion"; } || run
else
  run
fi

if ! yt-dlp --version &>/dev/null; then
  [ $isAndroid == true ] && pkgReinstall "python-yt-dlp" || pkgReinstall "yt-dlp"
fi
python3 -c "import curl_cffi; print(curl_cffi.__version__)" &>/dev/null || python3 -m pip install --no-cache-dir --force-reinstall curl-cffi &>/dev/null

print_ytdlp() {
  printf "${Red}              __     ${Reset}      ${White} __         ${Reset}${Red}       __  __           ${Reset}\n"
  printf "${Red}             |  \    ${Reset}      ${White}|  \        ${Reset}${Red}      |  \|  \          ${Reset}\n"
  printf "${Red}  __    __  _| \$\$_   ${Reset}      ${White} \\\$\$\       ${Reset}${Red}  ____| $\$| $\$  ______  ${Reset}\n"
  printf "${Red} |  \  |  \|   \$\$ \  ${Reset}      ${White}  \\\$\$\      ${Reset}${Red} /      $\$| $\$ /      \ ${Reset}\n"
  printf "${Red} | \$\$  | \$\$ \\$\$\$\$\$\$  ${Reset}      ${White}   >\$\$\     ${Reset}${Red}|  $\$\$\$\$\$\$| $\$|  $\$\$\$\$\$\ ${Reset}\n"
  printf "${Red} | \$\$  | \$\$  | \$\$ __ ${Reset}      ${White}  /  \$\$     ${Reset}${Red}| $\$  | $\$| $\$| $\$  | $\$${Reset}\n"
  printf "${Red} | \$\$__/ \$\$  | \$\$|  \ ${Reset}     ${White} /  \$\$      ${Reset}${Red}| $\$__| $\$| $\$| $\$__/ $\$${Reset}\n"
  printf "${Red}  \\$\$    \$\$   \\$\$  \$\$ ${Reset}     ${White}|  \$\$ ______ ${Reset}${Red}\\$\$    $\$| $\$| $\$    $\$ ${Reset}\n"
  printf "${Red}  _\\$\$\$\$\$\$\$    \\$\$\$\$ ${Reset}      ${White} \\$\$ |      \\ ${Reset}${Red}\\\$\$\$\$\$\$\$ \\$\$| $\$\$\$\$\$\$ ${Reset}\n"
  printf "${Red} |  \__| \$\$          ${Reset}      ${White}      \\$\$\$\$\$\$${Reset}${Red}             | \$\$       ${Reset}\n"
  printf "${Red}  \\$\$    \$\$                                 ${Reset} ${White} ${Reset}  ${Red}     | \$\$       ${Reset}\n"
  printf "${Red}   \\$\$\$\$\$\$                                        ${Reset}  ${White}  ${Reset}${Red}\\\$\$  ${Reset}\n"
  echo
}

crop_artwork() {
  mapfile -t songsListAfterDownload < <(ls -t "$Music"/*.mp3 2>/dev/null)
  totalSongsDownloaded=$((${#songsListAfterDownload[@]} - ${#songsListBeforeDownload[@]}))
  mapfile -t dlSongsList < <(printf '%s\n' "${songsListAfterDownload[@]}" | head -$totalSongsDownloaded)
  mapfile -t imagesListBeforeDownload < <(ls -t "$Music"/*.png 2>/dev/null)
  yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --skip-download --write-thumbnail --convert-thumbnails png "$url" -o "$Music/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
  [ -f "$Music/${playlist_title[0]}.jpg" ] && rm -f "$Music/${playlist_title[0]}.jpg"
  mapfile -t imagesListAfterDownload < <(ls -t "$Music"/*.png 2>/dev/null)
  mapfile -t dlImagesList < <(printf '%s\n' "${imagesListAfterDownload[@]}" | head -$totalSongsDownloaded)
  for ((i=0; i<$totalSongsDownloaded; i++)); do
    latest_mp3="${dlSongsList[i]}"
    latest_png="${dlImagesList[i]}"
  
    if [ -f "$latest_png" ]; then
      cropped_png="${latest_png%.*}.cropped.png"
      temp_mp3="${latest_mp3%.*}.temp.mp3"
      magick "$latest_png" -thumbnail 500x500^ -gravity center -extent 500x500 "$cropped_png"
    
      ffmpeg -i "$latest_mp3" -i "$cropped_png" -map 0 -map 1 -c copy -id3v2_version 3 -metadata:s:v title="Album cover" -metadata:s:v comment="Cover (front)" -y "$temp_mp3" &>/dev/null
    
      [ -f "$temp_mp3" ] && mv -f "$temp_mp3" "$latest_mp3"
      rm -f "$latest_png" "$cropped_png"
    fi
  done
}

playlistNameAsAlbumMetadata() {
  latest_video="$Movies/$(ls -t $Movies | grep -E '\.(mp4|mkv)$' | head -1)"
  ext="${latest_video##*.}"
  if grep -qF "playlist" <<< "$url"; then
    latest_infoJson=$(ls -t "$Movies"/*.info.json | head -1)
    if ffmpeg -i "$latest_video" 2>&1 | grep -q "PURL"; then
      playlistUrl=$(ffprobe -v error -show_entries format_tags=PURL -of default=noprint_wrappers=1:nokey=1 "$latest_video")
      ffmpeg -i "$latest_video" -c copy -metadata PURL= -metadata VURL="$playlistUrl" -y "${latest_video%.*}.temp.$ext"
      [ -f "${latest_video%.*}.temp.$ext" ] && mv -f "${latest_video%.*}.temp.$ext" "$latest_video"
      playlistUrl=$(jq -r '.id' "$latest_infoJson")
      ffmpeg -i "$latest_video" -c copy -metadata AURL="$playlistUrl" -y "${latest_video%.*}.temp.$ext"
      [ -f "${latest_video%.*}.temp.$ext" ] && mv -f "${latest_video%.*}.temp.$ext" "$latest_video"
    fi
    if ! ffmpeg -i "$latest_video" 2>&1 | grep -q "album"; then
      playlistTitle=$(jq -r '.title' "$latest_infoJson")
      ffmpeg -i "$latest_video" -c copy -metadata album="$playlistTitle" -y "${latest_video%.*}.temp.$ext"
      [ -f "${latest_video%.*}.temp.$ext" ] && mv -f "${latest_video%.*}.temp.$ext" "$latest_video"
    fi
    rm -f "$latest_infoJson"
  fi
}

audioFormatExtraction() {
  mapfile -t audioOnly < <(grep -E "audio only" <<< "$urlInfo")
  #jq -r '[.formats | reverse | .[] | select(.resolution == "audio only")] | .[] | {format_id: .format_id, ext: .ext, audio_channels: .audio_channels, filesize_approx: (((.filesize_approx / 1024 / 1024) * 100 | round ) / 100), acodec: .acodec, abr: ((.abr * 100 | round ) / 100), asr: (.asr / 1000), language: .language, format_note: .format_note, url: .url}' <<< "$infoJson"
  audioFormatsList=(); AIDs=(); AEXTs=(); CHs=(); AFILESIZEs=(); ACODECs=(); ABRs=(); ASRs=(); LANGUAGEs=(); AQUALITYs=()
  for ((i=$((${#audioOnly[@]}-1)); i>=0; i--)); do
    #echo "$((${#audioOnly[@]}-i)). ${audioOnly[i]}"
    j=$((${#audioOnly[@]}-1-i))
    audioFormat="${audioOnly[i]}"
    AIDs+=($(awk '{print $1}' <<< "$audioFormat"))
    AEXTs+=($(awk '{print $2}' <<< "$audioFormat"))
    CHs+=($(awk '{print $5}' <<< "$audioFormat"))
    AFILESIZEs+=($(awk '{print $7}' <<< "$audioFormat"))
    ACODECs+=($(awk '{print $13}' <<< "$audioFormat"))
    ABRs+=($(awk '{print $14}' <<< "$audioFormat"))
    ASRs+=($(awk '{print $15}' <<< "$audioFormat"))
    Language=$(awk '{print $16}' <<< "$audioFormat")
    LANGUAGEs+=(${Language//[\[\]]/})
    AQuality=$(awk '{print $17}' <<< "$audioFormat")
    AQUALITYs+=(${AQuality%,})
    audioFormatsList+=("ID:${AIDs[j]}|EXT:${AEXTs[j]}|CH:${CHs[j]}|SIZE:${AFILESIZEs[j]}|ACODEC:${ACODECs[j]}|ABR:${ABRs[j]}|ASR:${ASRs[j]}|LANG:${LANGUAGEs[j]}|QUALITY:${AQUALITYs[j]}")
  done
  if menu audioFormatsList bButtons; then
    audioFormatList="${audioFormatsList[selected]}"
    AID="${AIDs[selected]}"
    ABR="${ABRs[selected]}"
  fi
}


URLData() {
  urlInfo=$(yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F "$url" -q 2>&1)
  if echo "$urlInfo" | grep -qF "ERROR"; then
    echo -e "$bad ${Red}Failed to fetch URL data !!${Reset}"
    bash $fullScriptPath
    exit 1
  fi
  #echo "$urlInfo" | head -1
  #echo -e "\n\nvideo only:"
  #grep -E "video only" <<< "$urlInfo"
  #echo -e "\n\naudio only:"
  #grep -E "audio only" <<< "$urlInfo"
  #echo -e "\n\n$info VideoQuality | ABR | VID+AID: (AV01 video + MP4A audio) / (VP09 video + Opus audio) | images: (PNG/JPG/WEBP/GIF)\n"
  downloadOptions=(Video Audio Images)
  if menu downloadOptions bButtons; then
    downloadOption="${downloadOptions[selected]}"
    if [ "$downloadOption" == "Video" ]; then
      mapfile -t videoOnly < <(grep -E "video only" <<< "$urlInfo")
      #jq -r '(.duration) as $dur | [.formats | reverse | .[] | select(.resolution != "audio only" and .format_note != "storyboard")] | .[] | {format_id: .format_id, ext: .ext, resolution: .resolution, fps: .fps, filesize: ((((.filesize // ((.tbr * $dur * 1000) / 8)) / 1024 / 1024) * 100 | round ) / 100), vcodec: .vcodec, vbr: (((.vbr//.tbr) * 100 | round ) / 100), format_note: (.format_note // "\(.height)p"), url: .url}' <<< "$infoJson"
      #jq -r '.automatic_captions | to_entries[] | {locale: .key, srt: (.value[] | select(.ext=="srt") | .url), vtt: (.value[] | select(.ext=="vtt") | .url)}' <<< "$infoJson"
      formatsList=(); IDs=(); EXTs=(); RESOLUTIONs=(); FPSs=(); FILESIZEs=(); VCODECs=(); VBRs=(); QUALITYs=()
      for ((i=$((${#videoOnly[@]}-1)); i>=0; i--)); do
        #echo "$((${#videoOnly[@]}-i)). ${videoOnly[i]}"
        j=$((${#videoOnly[@]}-1-i))
        Format="${videoOnly[i]}"
        IDs+=($(awk '{print $1}' <<< "$Format"))
        EXTs+=($(awk '{print $2}' <<< "$Format"))
        RESOLUTIONs+=($(awk '{print $3}' <<< "$Format"))
        FPSs+=($(awk '{print $4}' <<< "$Format"))
        FILESIZEs+=($(awk '{print $6}' <<< "$Format"))
        VCODECs+=($(awk '{print $10}' <<< "$Format"))
        VBRs+=($(awk '{print $11}' <<< "$Format"))
        Quality=$(awk '{print $14}' <<< "$Format")
        QUALITYs+=(${Quality%,})
        formatsList+=("ID:${IDs[j]}|EXT:${EXTs[j]}|RES:${RESOLUTIONs[j]}|FPS:${FPSs[j]}|SIZE:${FILESIZEs[j]}|CODEC:${VCODECs[j]}|VBR:${VBRs[j]}|QUALITY:${QUALITYs[j]}")
      done
      if menu formatsList bButtons; then
        formatList="${formatsList[selected]}"
        ID="${IDs[selected]}"
        QUALITY="${QUALITYs[selected]}"
      fi
      audioFormatExtraction
      if [ -n "$formatList" ] && [ -n "$audioFormatList" ]; then
        echo -e "Selected video only: $formatList\nSelected audio only: $audioFormatList"
        format="$ID+$AID"
      elif [ -n "$formatList" ]; then
        echo "Selected video format: $formatList"
        format="$QUALITY"
      elif [ -n "$audioFormatList" ]; then
        echo "Selected audio only: $audioFormatList"
        format="$ABR"
      else
        format="bestvideo"
      fi
    elif [ "$downloadOption" == "Audio" ]; then
      audioFormatExtraction
      [ -n "$audioFormatList" ] && { echo "Selected audio only: $audioFormatList"; format="$ABR"; } || format="bestaudio"
    else
      #jq -r '.thumbnails[] | select(.resolution != null) | {id: .id, resolution: .resolution, url: .url}' <<< "$infoJson"
      format="images"
    fi
  fi
}

dl() {
    printf '\033[2J\033[3J\033[H'
    print_ytdlp
    read -r -p "Type URL: " url  # https://youtu.be/__NeP0RqACU
    grep -qF "?feature=shared" <<< "$url" && url=$(sed 's/\?feature=shared//' <<< "$url")
    echo -e "\n$running Fetching URL metadata...\n"
    infoJson=$(yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -j "$url" -q --no-warnings 2>/dev/null)
    playlist_id=($(jq -r '.playlist_id' <<< "$infoJson"))
    if [ "${playlist_id[0]}" != "null" ]; then
      mapfile -t playlist_title < <(jq -r '.playlist_title' <<< "$infoJson")
      mapfile -t playlist_uploader < <(jq -r '.playlist_uploader' <<< "$infoJson")
      playlist_uploader_id=($(jq -r '.playlist_uploader_id' <<< "$infoJson"))
      playlist_count=($(jq -r '.playlist_count' <<< "$infoJson"))
      echo -e "playlist_title: ${playlist_title[0]}\nplaylist_id: ${playlist_id[0]}\nplaylist_uploader: ${playlist_uploader[0]}\nplaylist_uploader_id: ${playlist_uploader_id[0]}\nplaylist_count: ${playlist_count[0]}"
      printf '%.0s─' $(seq 1 $cols); echo
    fi
    mapfile -t fulltitle < <(jq -r '.fulltitle' <<< "$infoJson")
    mapfile -t channel < <(jq -r '.channel' <<< "$infoJson")
    channel_is_verified=($(jq -r '.channel_is_verified' <<< "$infoJson"))
    channel_follower_count=($(jq -r '.channel_follower_count' <<< "$infoJson"))
    upload_date=($(jq -r '.upload_date' <<< "$infoJson"))
    mapfile -t uploader < <(jq -r '.uploader' <<< "$infoJson")
    uploader_id=($(jq -r '.uploader_id' <<< "$infoJson"))
    availability=($(jq -r '.availability' <<< "$infoJson"))
    duration=($(jq -r '.duration' <<< "$infoJson"))
    view_count=($(jq -r '.view_count' <<< "$infoJson"))
    like_count=($(jq -r '.like_count' <<< "$infoJson"))
    display_id=($(jq -r '.display_id' <<< "$infoJson"))
    for ((i=0; i<${#display_id[@]}; i++)); do
      dislikes=$(curl -sL "https://returnyoutubedislikeapi.com/votes?videoId=${display_id[i]}" | jq -r '.dislikes')
      echo -e "fulltitle: ${fulltitle[i]}\ndisplay_id: ${display_id[i]}\nchannel: ${channel[i]}\nchannel_is_verified: ${channel_is_verified[i]}\nchannel_follower_count: ${channel_follower_count[i]}\nupload_date: ${upload_date[i]}\nuploader: ${uploader[i]}\nuploader_id: ${uploader_id[i]}\navailability: ${availability[i]}\nduration: ${duration[i]}\nview_count: ${view_count[i]}\nlike_count: ${like_count[i]}\ndislikes: $dislikes"
      printf '%.0s─' $(seq 1 $cols); echo
    done
    if grep -qF "list" <<< "$url" || [ $playlist_id != null ]; then
      echo -e "$info The entered URL contain a playlist with a total of $playlist_count videos.\n"
      buttons=("<Entire>" "<Select>"); confirmPrompt "Download Entire playlist or Select videos?" "buttons" && choice="Entire" || choice="Select"
        if [ "$choice" == "Select" ]; then
          managePlaylistItems
          infoJson=$(yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -j "$url" --playlist-items "$playlist_items" -q --no-warnings 2>/dev/null)
        else
          echo -e "\n\n$notice Entire playlist selected !!"
        fi
      URLData
    else
      echo -e "\n\n"
      URLData
    fi
    [ -n "$playlist_items" ] && items_args="--playlist-items $playlist_items" || items_args=""
    mapfile -t songsListBeforeDownload < <(ls -t "$Music"/*.mp3 2>/dev/null)
  while true; do
    case "$format" in
      [Bb][Ee][Ss][Tt][Vv][Ii][Dd][Ee][Oo])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -qE 'video'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          [ $? -ne 0 ] && { cat $ytdl/ytdlp_error_log.txt; echo -e "${Yellow}Failed to download MP4!${Reset}"; }
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice Video unavailable !!"
        fi
        ;;
      4320* | 8[Kk] | [Ff][Uu][Hh][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '4320p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height<=4320]+bestaudio[ext=webm]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor --external-downloader-args "aria2c: -x 16 -s 16 --console-log-level=error --download-result=hide --summary-interval=0" $cert "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "${Yellow}Failed to download 4320p MKV! Falling back to default quality (bestvideo+bestaudio MKV).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 8k Quality unavailable !!"
        fi
        ;;
      2160* | 4[Kk] | [Uu][Hh][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '2160p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=2160]+bestaudio[ext=webm]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor --external-downloader-args "aria2c: -x 16 -s 16 --console-log-level=error --download-result=hide --summary-interval=0" $cert "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 2160p MKV! Falling back to default quality (bestvideo+bestaudio MKV).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 4k Quality unavailable !!"
        fi
        ;;
      1440* | 2[Kk] | [Qq][Hh][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '1440p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=1440]+bestaudio[ext=webm]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor --external-downloader-args "aria2c: -x 16 -s 16 --console-log-level=error --download-result=hide --summary-interval=0" $cert "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 1440p MKV! Falling back to default quality (bestvideo+bestaudio MKV).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 2k Quality unavailable !!"
        fi
        ;;
      1080* | [Ff][Hh][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '1080p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=1080]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "${Yellow}Failed to download 1080p MKV! Falling back to default quality (bestvideo+bestaudio MKV).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice FHD Quality unavailable !!"
        fi
        ;;
      720* | [Hh][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '720p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=720]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 720p MP4! Falling back to default quality (bestvideo+bestaudio MP4).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice HD Quality unavailable !!"
        fi
        ;;
      480* | [Ss][Dd])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '480p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=480]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 480p MP4! Falling back to default quality (bestvideo+bestaudio MP4).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice SD Quality unavailable !!"
        fi
        ;;
      360*)
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '360p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=360]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 360p MP4! Falling back to default quality (bestvideo+bestaudio MP4).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 360p Quality unavailable !!"
        fi
        ;;
      240*)
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '240p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=240]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 240p MP4! Falling back to default quality (bestvideo+bestaudio MP4).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 240p Quality unavailable !!"
        fi
        ;;
      144*)
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E '144p'; then
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f 'bestvideo[height=144]+bestaudio[ext=m4a]' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download 144p MP4! Falling back to default quality (bestvideo+bestaudio MP4).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --force-overwrite -f 'bestvideo+bestaudio' $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mp4 --embed-thumbnail --add-metadata --write-subs --sub-lang all --sub-format srt --convert-subs srt --sponsorblock-mark sponsor "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          fi
          playlistNameAsAlbumMetadata
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice 144p Quality unavailable !!"
        fi
        ;;
      [Bb][Ee][Ss][Tt][Aa][Uu][Dd][Ii][Oo])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -q -E 'Default'; then
          if grep -qE "/youtube.com|w.youtube.com|/youtu.be|/music.youtube.com" <<< "$url"; then
              yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -x --ffmpeg-location $(dirname $(command -v ffmpeg)) --audio-format mp3 $items_args --no-embed-thumbnail --add-metadata --write-subs --sub-lang "all,-live_chat" --sub-format srt --convert-subs srt --sponsorblock-remove music_offtopic "$url" -o "$Music/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
              [ $? -eq 0 ] && crop_artwork || { cat $ytdl/ytdlp_error_log.txt; echo -e "${Yellow}Failed to download MP3 from YouTube!${Reset}"; }
          else
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -x --ffmpeg-location $(dirname $(command -v ffmpeg)) --audio-format mp3 $items_args --embed-thumbnail --add-metadata --write-subs --sub-lang "all,-live_chat" --sub-format srt --convert-subs srt --sponsorblock-remove music_offtopic $url -o "$Music/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt  # sponsorblock categories: sponsor, intro, outro, selfpromo, preview, filler, interaction, music_offtopic, hook, poi_highlight, chapter, all (default)
            [ $? -ne 0 ] && { cat $ytdl/ytdlp_error_log.txt; echo -e "${Yellow}Failed to download MP3!${Reset}"; }
          fi
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice Audio unavailable !!"
        fi
        ;;
      *[Kk])
        if yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -F $url | grep -qE "$format"; then
          if grep -qE "/youtube.com|w.youtube.com|/youtu.be|/music.youtube.com" <<< "$url"; then
              yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -x --ffmpeg-location $(dirname $(command -v ffmpeg)) --audio-format mp3 $items_args --audio-quality ${format} --no-embed-thumbnail --add-metadata --write-subs --sub-lang "all,-live_chat" --sub-format vtt --sponsorblock-remove music_offtopic $url -o "$Music/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
              [ $? -eq 0 ] && crop_artwork || { cat $ytdl/ytdlp_error_log.txt; echo -e "${Yellow}Failed to download MP3 from YouTube!${Reset}"; }
          else
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -x --ffmpeg-location $(dirname $(command -v ffmpeg)) --audio-format mp3 $items_args --audio-quality ${format} --embed-thumbnail --add-metadata --write-subs --sub-lang "all,-live_chat" --sub-format vtt --sponsorblock-remove music_offtopic $url -o "$Music/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt  # --sponsorblock-remove all  # Remove all sponsor segments
            [ $? -ne 0 ] && { cat $ytdl/ytdlp_error_log.txt; echo -e "${Yellow}Failed to download MP3!${Reset}"; }
          fi
          echo; read -p "Press Enter to continue..."
          break
        else
          echo -e "$notice Selected Audio Format $format unavailable !!"
        fi
        ;;
      +([0-9])'+'+([0-9]) )
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github -f "$format" $items_args --ffmpeg-location $(dirname $(command -v ffmpeg)) --merge-output-format mkv --embed-thumbnail --add-metadata --write-info-json --write-subs --sub-lang all --sub-format vtt --sponsorblock-mark sponsor --external-downloader-args "aria2c: -x 16 -s 16 --console-log-level=error --download-result=hide --summary-interval=0" $cert "$url" -o "$Movies/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download Selected formate code $format in MKV!${Reset}"
          else
            playlistNameAsAlbumMetadata
            echo; read -p "Press Enter to continue..."
            break
          fi
        ;;
      [Pp][Nn][Gg] | [Jj][Pp][Gg] | [Jj][Pp][Ee][Gg] | [Ww][Ee][Bb][Pp] | [Gg][Ii][Ff] | [Ii][Mm][Aa][Gg][Ee][Ss])
        yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --skip-download --write-thumbnail --ffmpeg-location $(dirname $(command -v ffmpeg)) --convert-thumbnails png "$url" -o "$Pictures/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
        if [ $? -ne 0 ]; then
          cat $ytdl/ytdlp_error_log.txt
          echo -e "$notice ${Yellow}Failed to download Images as PNG! Falling back to JPG format.${Reset}"
          yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --skip-download --write-thumbnail --ffmpeg-location $(dirname $(command -v ffmpeg)) --convert-thumbnails jpg "$url" -o "$Pictures/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
          if [ $? -ne 0 ]; then
            cat $ytdl/ytdlp_error_log.txt
            echo -e "$notice ${Yellow}Failed to download Images as JPG! Falling back to default format (WEBP).${Reset}"
            yt-dlp --impersonate chrome --js-runtimes deno --remote-components ejs:github --skip-download --write-thumbnail "$url" -o "$Pictures/%(title)s.%(ext)s" -q --progress 2> $ytdl/ytdlp_error_log.txt
            if [ $? -ne 0 ]; then
              cat $ytdl/ytdlp_error_log.txt
              echo -e "$notice ${Yellow}Failed to download Images !!${Reset}"
            else
              latest_webp=$(ls -t "$Pictures"/*.webp | head -1)
              ffmpeg -i "$latest_webp" "${latest_webp%.*}.png" &>/dev/null || ffmpeg -i "$latest_webp" "${latest_webp%.*}.jpg" &>/dev/null 2>&1
              ([ -f "${latest_webp%.*}.png" ] && [ -f "${latest_webp%.*}.jpg" ]) && rm -f "$latest_webp"
              echo; read -p "Press Enter to continue..."
              break
            fi
          else
            echo; read -p "Press Enter to continue..."
            break
          fi
        else
          echo; read -p "Press Enter to continue..."
          break
        fi
        ;;
      *)
        echo -e "$info Invalid input !!"
        Sleep 1
        printf '\033[2J\033[3J\033[H'
        print_ytdlp
        URLData
        ;;
    esac
  done
}

installYtmRs() {
  [ -f /Applications/ytm-rs.app/Contents/MacOS/ytm-rs ] && ytmRsVersion=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" /Applications/ytm-rs.app/Contents/Info.plist)
  ghResp=$(curl -sL https://api.github.com/repos/grapedjuice/ytm-rs/releases/latest)
  rv=$(jq -r '.tag_name | sub("^v"; "")' <<< "$ghResp")
  [ $(uname -m) == "x86_64" ] && ew="macos-x86_64.dmg" || ew="macos-aarch64.dmg"
  if [ "$ytmRsVersion" != "$rv" ]; then
    dlUrl=$(jq -r --arg ew "$ew" '.assets[].browser_download_url | select(endswith($ew))' <<< "$ghResp"); filePath=$HOME/Downloads/$(basename $dlUrl)
    while true; do
      curl -L --progress-bar -C - -o $filePath $dlUrl && break || sleep 5
    done
    [ -f $filePath ] && open $filePath
  fi
}

printf '\033[2J\033[3J\033[H'  # fully clear the screen and reset scrollback  # \033[2J: Clears visible screen. # \033[3J: Clears scrollback buffer (macOS). # \033[H: Moves cursor to top-left.
input=2
while true; do
  options=("Update" "Online Play" "Download" "Tools" "Player" "Reinstall" "Uninstall")
  menu "options" "eButtons" "" "" "$input" && input="$selected"
  case "${options[input]}" in
    Update)
      updates
      dependencies
      if [ $isMacOS == true ]; then
        brewUpdate "vlc"
        brewUpdate "aural"
        brewUpdate "freetube"
        installYtmRs
      fi
      ;;
    Online\ Play)
      if [ $isMacOS == true ]; then
        echo -e "$running Installing Online Player..."
        brewInstall "freetube" && open -a "FreeTube"  # install and open freetube for online YT video playback
        installYtmRs && open -a ytm-rs &>/dev/null
      fi
      ;;
    Download) dl ;;
    Tools)
      tools=("Video→Video" "Video→Audio" "Video→Ringtone" "Audio+→Video" "Audio→Audio" "Audio→Ringtone" "Audio→Images" "Images+→Audio" "Images→Images" "Animations" "PDF")
      selected_tool=0
      while true; do
        menu tools bButtons "" "" $selected_tool && selected_tool=$selected || break
        case "${tools[selected_tool]}" in
          "Video→Video")
            v2v=("MKV→MP4" "MP4→MKV")
            selected_v2v=0
            while true; do
              menu v2v bButtons "" "" $selected_v2v && selected_v2v=$selected || break
              case "${v2v[selected_v2v]}" in
                "MKV→MP4") fileSelector "mkv" && MKV2MP4 "$filePath" ;;
                "MP4→MKV") fileSelector "mp4" && MP42MKV "$filePath" ;;
              esac
            done
            ;;
          "Video→Audio")
            v2a=("MKV→MP3" "MP4→MP3" "MKV→M4A" "MP4→M4A")
            selected_v2a=0
            while true; do
              menu v2a bButtons "" "" $selected_v2a && selected_v2a=$selected || break
              case "${v2a[selected_v2a]}" in
                "MKV→MP3"|"MP4→MP3")
                  [ "${v2a[selected_v2a]}" == "MKV→MP3" ] && video_ext=mkv || video_ext=mp4
                  fileSelector "$video_ext" && Video2MP3 "$filePath"
                  ;;
                "MKV→M4A"|"MP4→M4A")
                  [ "${v2a[selected_v2a]}" == "MKV→M4A" ] && video_ext=mkv || video_ext=mp4
                  fileSelector "$video_ext" && Video2M4A "$filePath"
                  ;;
              esac
            done
            ;;
          "Video→Ringtone")
            v2r=("MKV→MP3Ringtone" "MP4→MP3Ringtone" "MKV→M4ARingtone" "MP4→M4ARingtone")
            selected_v2r=0
            while true; do
              menu v2r bButtons "" "" $selected_v2r && selected_v2r=$selected || break
              case "${v2r[selected_v2r]}" in
                "MKV→MP3Ringtone"|"MP4→MP3Ringtone")
                  [ "${v2r[selected_v2r]}" == "MKV→MP3Ringtone" ] && video_ext=mkv || video_ext=mp4
                  if fileSelector $video_ext; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && Video2MP3Ringtone "$filePath" "$start_time"
                  fi
                  ;;
                "MKV→M4ARingtone"|"MP4→M4ARingtone")
                  [ "${v2r[selected_v2r]}" == "MKV→M4ARingtone" ] && video_ext=mkv || video_ext=mp4
                  if fileSelector $video_ext; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && Video2M4ARingtone "$filePath" "$start_time"
                  fi
                  ;;
              esac
            done
            ;;
          "Audio+→Video")
            aP2v=("WEBM+→WEBM" "WEBM+→MP4" "M4A+→WEBM" "M4A+→MP4")
            selected_aP2v=0
            while true; do
              menu aP2v bButtons "" "" $selected_aP2v && selected_aP2v=$selected || break
              case "${aP2v[selected_aP2v]}" in
                "WEBM+→WEBM") audio_ext=webm; video_ext=webm ;;
                "WEBM+→MP4") audio_ext=webm; video_ext=mp4 ;;
                "M4A+→WEBM") audio_ext=m4a; video_ext=webm ;;
                "M4A+→MP4") audio_ext=m4a; video_ext=mp4 ;;
              esac
              if fileSelector $audio_ext; then
                audioPath="$filePath"
                fileSelector $video_ext && AudioP2Video "$audioPath" "$filePath"
              fi
            done
            ;;
          "Audio→Audio")
            a2a=("M4A→MP3" "MP3→M4A")
            selected_a2a=0
            while true; do
              menu a2a bButtons "" "" $selected_a2a && selected_a2a=$selected || break
              case "${a2a[selected_a2a]}" in
                "M4A→MP3") fileSelector m4a && M4A2MP3 "$filePath" ;;
                "MP3→M4A") fileSelector mp3 && MP32M4A "$filePath" ;;
              esac
            done
            ;;
          "Audio→Ringtone")
            a2r=("MP3→MP3Ringtone" "M4A→M4ARingtone" "M4A→MP3Ringtone" "MP3→M4ARingtone")
            selected_a2r=0
            while true; do
              menu a2r bButtons "" "" $selected_a2r && selected_a2r=$selected || break
              case "${a2r[selected_a2r]}" in
                "MP3→MP3Ringtone"|"M4A→M4ARingtone")
                  [ "${a2r[selected_a2r]}" == "MP3→MP3Ringtone" ] && audio_ext=mp3 || audio_ext=m4a
                  if fileSelector $audio_ext; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && Audio2AudioRingtone "$filePath" "$start_time"
                  fi
                  ;;
                "M4A→MP3Ringtone")
                  if fileSelector m4a; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && M4A2MP3Ringtone "$filePath" "$start_time"
                  fi
                  ;;
                "MP3→M4ARingtone")
                  if fileSelector mp3; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && MP32M4ARingtone "$filePath" "$start_time"
                  fi
                  ;;
              esac
            done
            ;;
          "Audio→Images")
            a2i=("MP3→JPG" "M4A→JPG")
            selected_a2i=0
            while true; do
              menu a2i bButtons "" "" $selected_a2i && selected_a2i=$selected || break
              [ "${a2i[selected_a2i]}" == "MP3→JPG" ] && fileSelector mp3 || fileSelector m4a
              if [ -f "$filePath" ]; then
                mkdir -p $Pictures/Convert
                fileName=$(basename "$filePath")
                fileNameWOExt=${fileName%.*}
                ffmpeg -y -v quiet -i "$filePath" -map 0:v:0 -c copy "$Pictures/Convert/$fileNameWOExt.jpg"
              fi
            done
            ;;
          "Images+→Audio")
            iP2a=("JPG+→MP3" "JPG+→M4A" "PNG+→MP3" "PNG+→M4A")
            selected_iP2a=0
            while true; do
              menu iP2a bButtons "" "" $selected_iP2a && selected_iP2a=$selected || break
              case "${iP2a[selected_iP2a]}" in
                "JPG+→MP3") images_ext=jpg; audio_ext=mp3 ;;
                "JPG+→M4A") images_ext=jpg; audio_ext=m4a ;;
                "PNG+→MP3") images_ext=png; audio_ext=mp3 ;;
                "PNG+→M4A") images_ext=png; audio_ext=m4a ;;
              esac
              if fileSelector $images_ext; then
                imagesPath="$filePath"
                fileSelector $audio_ext && "$imagesPath" "$filePath"
              fi
            done
            ;;
          "Images→Images")
            i2i=("WEBP→PNG" "WEBP→JPG" "PNG→WEBP" "PNG→JPG" "JPG→WEBP" "JPG→PNG")
            selected_i2i=0
            while true; do
              menu i2i bButtons "" "" $selected_i2i && selected_i2i=$selected || break
              case "${i2i[selected_i2i]}" in
                "WEBP→PNG") images_ext=webp CONVERT2=png ;;
                "WEBP→JPG") images_ext=webp CONVERT2=jpg ;;
                "PNG→WEBP") images_ext=png CONVERT2=webp ;;
                "PNG→JPG") images_ext=png CONVERT2=jpg ;;
                "JPG→WEBP") images_ext=jpg CONVERT2=webp ;;
                "JPG→PNG") images_ext=jpg CONVERT2=png ;;
              esac
              fileSelector $images_ext && Images2Images "$filePath" "$CONVERT2"
            done
            ;;
          "Animations")
            opts=("MKV→GIF" "MP4→GIF" "GIF→MP4" "GIF→MKV")
            selected_opts=0
            while true; do
              menu opts bButtons "" "" $selected_opts && selected_opts=$selected || break
              case "${opts[selected_opts]}" in
                "MKV→GIF"|"MP4→GIF")
                  [ "${opts[selected_opts]}" == "MKV→GIF" ] && video_ext=mkv || video_ext=mp4
                  if fileSelector $video_ext; then
                    read -r -p "StartTime: " -i "00:00" -e start_time
                    [ -n "$start_time" ] && Video2GIF "$filePath" "$start_time"
                  fi
                  ;;
                "GIF→MP4"|"GIF→MKV")
                  [ "${opts[selected_opts]}" == "GIF→MP4" ] && CONVERT2=mp4 || CONVERT2=mkv
                  fileSelector gif && GIF2Video "$filePath" "$CONVERT2"
                  ;;
              esac
            done
            ;;
          "PDF")
            ! qpdf --version &>/dev/null && pkgInstall "qpdf"
            opt=("Encrypt" "Decrypt" "Images→PDF" "PDF→Images")
            selected_opt=0
            while true; do
              menu opt bButtons "" "" $selected_opt && selected_opt=$selected || break
              if [ "${opt[selected_opt]}" == "Encrypt" ]; then
                if fileSelector pdf; then
                  filePathWOExt=${filePath%.*}
                  file_ext=${filePath##*.}
                  read -r -p "Password: " -i "ABCD1234" -e password
                  [ -n "$password" ] && qpdf --encrypt $password $password 256 -- "$filePath" "${filePathWOExt}_locked.$file_ext"
                fi
              elif [ "${opt[selected_opt]}" == "Decrypt" ]; then
                if fileSelector pdf; then
                  filePathWOExt=${filePath%.*}
                  file_ext=${filePath##*.}
                  read -r -p "Password: " -i "ABCD1234" -e password
                  [ -n "$password" ] && qpdf --password=$password --decrypt "$filePath" "${filePathWOExt}_unlocked.$file_ext"
                fi
              elif [ "${opt[selected_opt]}"  == "Images→PDF" ]; then
                if fileSelector jpg; then
                  filePathWOExt=${filePath%.*}
                  magick "$filePath" -page A4 -format pdf "$filePathWOExt.pdf"
                fi
              elif [ "${opt[selected_opt]}"  == "PDF→Images" ]; then
                if fileSelector pdf; then
                  filePathWOExt=${filePath%.*}
                  magick "$filePath" "${filePathWOExt}%d.jpg"
                fi
              fi
            done
            ;;
        esac
      done
      ;;
    Player)
      if [ $isMacOS == true ]; then
        ehco -e "$running Installing Player..."
        brewInstall "vlc"  # install vlc player for local/remote video playback
        brewInstall "aural"  # install aural player for local audio playback
      fi
      ;;
    Reinstall)
      if [ $isMacOS == true ]; then
        portReinstall "jq"
        portReinstall "aria2"
        portReinstall "python"
        portReinstall "ffmpeg"
        portReinstall "yt-dlp"
        #portReinstall "$lNJs"
        portReinstall "deno"
        portReinstall "Imagemagick7"
      fi
      ;;
    Uninstall)
      confirmPrompt "Are you sure you want to uninstall ytdl?" "ynButtons" "1" && response=Yes || response=No
      case "$response" in
        Yes)
          echo -ne "${Red}Type 'yes' in capital to continue: ${Reset}" && read -r userInput
          case "$userInput" in
            YES)
              [ -d "$ytdl" ] && rm -rf "$ytdl"
              [ -f "$HOME/.ytdl.sh" ] && rm -f "$HOME/.ytdl.sh"
              if [ $isAndroid == true ]; then
                [ -f "$PREFIX/bin/ytdl" ] && rm -f "$PREFIX/bin/ytdl"
                [ -f "$HOME/.shortcuts/ytdl" ] && rm -f "$HOME/.shortcuts/ytdl"
                [ -f "$HOME/.termux/widget/dynamic_shortcuts/ytdl" ] && rm -f "$HOME/.termux/widget/dynamic_shortcuts/ytdl"
              elif [ $isMacOS == true ]; then
                [ -f "/usr/local/bin/ytdl" ] && rm -f "/usr/local/bin/ytdl"
              else
                [ -f "/usr/local/bin/ytdl" ] && sudo rm -f "/usr/local/bin/ytdl"
              fi
              confirmPrompt "Do you want to remove this script-related dependency?" "ynButtons" "1" && response=Yes || response=No
              case "$response" in
                Yes)
                  pkgUninstall "jq"
                  pkgUninstall "aria2c"
                  python3 -m pip show curl-cffi &>/dev/null && python3 -m pip uninstall curl-cffi --break-system-packages -y &>/dev/null
                  pkgUninstall "python"
                  pkgUninstall "ffmpeg"
                  [ $isAndroid == true ] && pkgUninstall "python-yt-dlp" || pkgUninstall "yt-dlp"
                  [ $isMacOS == false ] && pkgUninstall "node" #|| portUninstall "$lNJs"
                  [ $isFedora == true ] && { rm -rf ~/.deno ~/.cache/deno; sed -i '/\.deno\/env/d' ~/.bashrc; source ~/.bashrc; } || pkgUninstall "deno"
                  [ $isMacOS == true ] && portUninstall "Imagemagick7" || pkgUninstall "imagemagick"
                  ;;
              esac
              confirmPrompt "Do you want to remove Player?" "ynButtons" "1" && response=Yes || response=No
              case "$response" in
                Yes)
                  if [ $isMacOS == true ]; then
                    pkgUninstall "vlc"
                    pkgUninstall "aural"
                    pkgUninstall "freetube"
                    rm -rf /Applications/ytm-rs.app &>/dev/null
                  fi
                  ;;
              esac
              printf '\033[2J\033[3J\033[H'
              echo -e "$good ${Yellow}ytdl has been uninstalled successfully :(${Reset}"
              echo -e "💔 ${Yellow}We're sorry to see you go. Feel free to reinstall anytime!${Reset}"
              if [ $isAndroid == true ]; then termux-open "https://github.com/arghya339/ytdl"; elif [ $isMacOS == true ]; then open "https://github.com/arghya339/ytdl"; else xdg-open "https://github.com/arghya339/ytdl" &>/dev/null; fi
              ;;
          esac
        ;;
      esac
    ;;
  esac
done
###############################################
