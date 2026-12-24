function ytmp3 --description 'Save audio as MP3 in ~/Music (media you own or may download)'
    if test (count $argv) -eq 0
        echo "usage: ytmp3 URL...  (only for media you own or have permission to download)"
        return 2
    end
    yt-dlp --no-playlist -x --audio-format mp3 --audio-quality 0 \
        --embed-thumbnail --embed-metadata \
        -o "$HOME/Music/%(title)s.%(ext)s" $argv
end
