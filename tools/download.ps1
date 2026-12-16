# Downloads every episode of this repo into neat subject folders, with the
# English subtitles built into each MP4. Run it again any time: it only
# fetches episodes you don't have yet (or ones that were re-uploaded).
#
#   irm https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.ps1 | iex
#
# Pick a different folder:
#   $env:CSE_VIDEOS_DIR = "D:\Videos"; irm https://raw.githubusercontent.com/peterish8/cloud-bigdata-explainers/main/tools/download.ps1 | iex
#
# Optional settings (environment variables):
#   CSE_VIDEOS_DIR  where to save
#   CSE_ONLY        only download paths containing this text, e.g. $env:CSE_ONLY = "Maths"
#   GITHUB_TOKEN    a GitHub token, only needed if GitHub says "rate limit"

& {
    $Repo   = 'peterish8/cloud-bigdata-explainers'
    $Branch = 'main'
    $Name   = $Repo.Split('/')[1]
    $ProgressPreference = 'SilentlyContinue'   # Windows PowerShell downloads crawl with the progress bar on
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch {}

    function Say([string]$m)  { Write-Host $m }
    function Warn([string]$m) { Write-Host "Warning: $m" -ForegroundColor Yellow }
    function Fail([string]$m) { Write-Host "Error: $m" -ForegroundColor Red }

    # Where the videos go ----------------------------------------------------
    if ($args.Count -gt 0 -and $args[0]) { $Dest = [string]$args[0] }
    elseif ($env:CSE_VIDEOS_DIR)          { $Dest = $env:CSE_VIDEOS_DIR }
    else {
        $videos = [Environment]::GetFolderPath('MyVideos')
        if (-not $videos) { $videos = Join-Path $HOME 'Videos' }
        $Dest = Join-Path $videos $Name
    }
    try { New-Item -ItemType Directory -Force -Path $Dest -ErrorAction Stop | Out-Null }
    catch { Fail "Couldn't create the folder: $Dest"; return }
    $Dest  = (Resolve-Path -LiteralPath $Dest).ProviderPath
    $State = Join-Path $Dest '.download-state'

    # Tools -------------------------------------------------------------------
    $curl = Get-Command curl.exe, curl -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $ffmpeg  = Get-Command ffmpeg  -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $ffprobe = Get-Command ffprobe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $ffmpeg) {
        Warn "ffmpeg isn't installed, so subtitles will be saved as a .srt file next to each video"
        Warn "(VLC still picks them up). To have them built into the MP4, install ffmpeg:"
        Warn "  winget install --id Gyan.FFmpeg -e"
        Warn "then close PowerShell, open it again and run this command again."
        Say ""
    }

    function Pretty([string]$part) {
        if ($part -match '^sem(\d+)$')  { return "Semester $($Matches[1])" }
        if ($part -match '^gsoc-(.+)$') { return "GSoC $($Matches[1])" }
        return ($part -replace '-', ' ')
    }

    function Fetch([string]$url, [string]$file) {
        if ($curl) {
            & $curl.Path -fL --retry 3 --retry-delay 2 --progress-bar -o $file $url
            if ($LASTEXITCODE -eq 0) { return $true }
            if ($LASTEXITCODE -eq 22) { return $false }   # the file isn't there (404)
            # curl.exe can trip over some networks' certificate checks: try PowerShell's own downloader once
        }
        try { Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing -ErrorAction Stop; return $true }
        catch { return $false }
    }

    function HasSubs([string]$file) {
        if (-not $ffprobe) { return $false }
        $o = & $ffprobe.Path '-v' 'error' '-select_streams' 's' '-show_entries' 'stream=index' '-of' 'csv=p=0' $file 2>$null
        return [bool]("$o".Trim())
    }

    function Embed([string]$video, [string]$srt, [string]$out) {
        # Every option is quoted so PowerShell hands it to ffmpeg exactly as written.
        & $ffmpeg.Path '-nostdin' '-loglevel' 'error' '-y' '-i' $video '-i' $srt '-map' '0' '-map' '1' `
            '-c' 'copy' '-c:s' 'mov_text' '-metadata:s:s:0' 'language=eng' '-metadata:s:s:0' 'title=English' `
            '-metadata:s:s:0' 'handler_name=English' '-movflags' '+faststart' $out
        return ($LASTEXITCODE -eq 0)
    }

    function Put([string]$from, [string]$to) {   # move, replacing what's there
        if (Test-Path -LiteralPath $to) { Remove-Item -LiteralPath $to -Force }
        Move-Item -LiteralPath $from -Destination $to
    }

    function Drop([string[]]$files) {
        foreach ($f in $files) { if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force } }
    }

    # What we already have: repo path -> version (git sha) ---------------------
    $known = @{}
    if (Test-Path -LiteralPath $State) {
        foreach ($line in [IO.File]::ReadAllLines($State)) {
            $bits = $line.Split("`t")
            if ($bits.Count -eq 2) { $known[$bits[1]] = $bits[0] }
        }
    }
    function SaveState {
        $lines = foreach ($k in ($known.Keys | Sort-Object)) { "$($known[$k])`t$k" }
        [IO.File]::WriteAllLines($State, [string[]]@($lines))
    }

    # Ask GitHub what's in the repo right now ----------------------------------
    Say "Checking $Repo for episodes..."
    $headers = @{ 'Accept' = 'application/vnd.github+json'; 'User-Agent' = 'cse-video-downloader' }
    $token = if ($env:GITHUB_TOKEN) { $env:GITHUB_TOKEN } else { $env:GH_TOKEN }
    if ($token) { $headers['Authorization'] = "Bearer $token" }
    try {
        $tree = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/git/trees/$($Branch)?recursive=1" -Headers $headers -UseBasicParsing -ErrorAction Stop
    } catch {
        $msg = "$($_.ErrorDetails.Message) $($_.Exception.Message)"
        if ($msg -match 'rate limit') {
            Fail "GitHub only allows 60 checks an hour from one internet connection, and that's used up. Wait a while and run it again."
        } else {
            Fail "Couldn't get the episode list from GitHub. Check your internet and try again. ($($_.Exception.Message))"
        }
        return
    }

    $files  = @{}
    foreach ($t in $tree.tree) { if ($t.type -eq 'blob') { $files[$t.path] = $t.sha } }
    $videos = @($tree.tree | Where-Object { $_.type -eq 'blob' -and $_.path -like '*.mp4' })
    if ($env:CSE_ONLY) { $videos = @($videos | Where-Object { $_.path.Contains($env:CSE_ONLY) }) }
    $total = $videos.Count
    if ($total -eq 0) { Fail "No videos found in $Repo."; return }
    $word = if ($total -eq 1) { 'video' } else { 'videos' }
    Say "Found $total $word. Saving to: $Dest"
    Say ""

    $new = 0; $updated = 0; $skipped = 0; $failed = 0; $i = 0
    foreach ($v in $videos) {
        $i++
        $path  = $v.path
        $parts = $path.Split('/')
        $dir   = $Dest
        $shown = @()
        for ($k = 0; $k -lt $parts.Count - 1; $k++) { $p = Pretty $parts[$k]; $dir = Join-Path $dir $p; $shown += $p }
        $file  = $parts[-1]
        $rel   = (@($shown) + $file) -join '\'
        $out   = Join-Path $dir $file
        $base  = [IO.Path]::GetFileNameWithoutExtension($file)
        $side  = Join-Path $dir "$base.srt"
        $folder  = if ($parts.Count -gt 1) { ($parts[0..($parts.Count - 2)] -join '/') + '/' } else { '' }
        $srtRepo = "$($folder)subtitles/$base.srt"
        $have  = $known[$path]

        if ((Test-Path -LiteralPath $out) -and ((-not $have) -or $have -eq $v.sha)) {
            # Already here. If ffmpeg was installed since, move the sidecar .srt inside.
            if ($ffmpeg -and (Test-Path -LiteralPath $side) -and -not (HasSubs $out)) {
                Say "[$i/$total] Adding subtitles inside: $rel"
                if (Embed $out $side "$out.tmp.mp4") { Put "$out.tmp.mp4" $out; Drop $side } else { Drop "$out.tmp.mp4" }
            }
            if (-not $have) { $known[$path] = $v.sha; SaveState }
            $skipped++; continue
        }

        $action = if (Test-Path -LiteralPath $out) { 'Updating' } else { 'Downloading' }
        Say "[$i/$total] $($action): $rel"
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $part = "$out.part"; $srtPart = "$out.srt.part"; $tmp = "$out.tmp.mp4"
        Drop $part, $srtPart, $tmp
        if (-not (Fetch "https://raw.githubusercontent.com/$Repo/$Branch/$path" $part)) {
            Warn "couldn't download $path, it will be tried again next time."
            Drop $part; $failed++; continue
        }
        $gotSrt = $false
        if ($files.ContainsKey($srtRepo)) {
            $gotSrt = Fetch "https://raw.githubusercontent.com/$Repo/$Branch/$srtRepo" $srtPart
        }
        if ($gotSrt -and $ffmpeg) {
            if (Embed $part $srtPart $tmp) {
                Put $tmp $out; Drop $part, $srtPart, $side
            } else {
                Warn "couldn't put the subtitles inside $rel, keeping them as a .srt next to it."
                Drop $tmp; Put $part $out; Put $srtPart $side
            }
        } else {
            Put $part $out
            if ($gotSrt) { Put $srtPart $side } else { Drop $srtPart }
        }
        $known[$path] = $v.sha; SaveState
        if ($action -eq 'Updating') { $updated++ } else { $new++ }
    }

    if (($new + $updated + $failed) -gt 0) { Say "" }
    $msg = "Done. $new new, $updated updated, $skipped already here"
    if ($failed -gt 0) { $msg += ", $failed failed" }
    Say "$msg."
    if ($failed -gt 0) { Say "Run the same command again to retry the ones that failed." }
    Say "Your videos are in: $Dest"
} @args
