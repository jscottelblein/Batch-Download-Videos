<#
.VERSION
    1.0 "Hello World!"

.LICENSE
    Required Notice: Copyright (c) 2026 Scott Elblein
    SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

.SYNOPSIS
    Batch downloads videos from a text file using yt-dlp.

.DESCRIPTION
    Features:
    - Reads a text file containing one video URL per line.
    - Automatically downloads the highest available video and audio quality.
    - Saves video captions/descriptions as .description files, when available.
    - Includes unique video IDs in filenames to prevent naming collisions.
    - Supports optional Instagram username/password authentication.
    - Supports authentication using browser cookies.
    - Supports authentication using an exported cookies.txt file.
    - Supports specifying a custom output directory.
    - Defaults to .\Downloaded\ in the current working directory.
    - Automatically organizes downloads into site-specific subdirectories.
    - Only creates site directories when processing URLs from those sites.
    - Stores descriptions alongside their respective videos.
    - Recursively searches the output directory for existing downloads.
    - Automatically relocates existing videos into the correct site directory.
    - Relocates accompanying .description files.
    - Matches existing files by video ID or exact expected filename.
    - Supports legacy filenames without video IDs.
    - Avoids relocating ambiguous matches.
    - Prevents overwriting files during relocation.
    - Attempts to roll back partially completed relocations.
    - Supports disabling automatic relocation using NoRelocate.
    - Optionally removes successfully processed URLs from the input file.
    - Immediately updates the input file after each successful download
      or relocation when CleanInput is enabled.
    - Uses temporary files when updating the input file.
    - Automatically creates missing output, site, and log directories.
    - Skips blank lines and lines beginning with #.
    - Resumes partially downloaded videos.
    - Prevents overwriting existing downloads.
    - Prevents downloading entire playlists when an individual video is specified.
    - Uses Windows-compatible filenames.
    - Continues processing if a download fails.
    - Displays live yt-dlp output in the terminal.
    - Displays download progress on a single continuously updating line.
    - Retains yt-dlp's native progress update frequency.
    - Displays warnings, errors, and other messages on separate lines.
    - Supports optional reduced verbosity using Quiet.
    - Quiet mode retains download progress, warnings, and errors.
    - Logs failed downloads to .\Logs\Failed.log.
    - Records the timestamp, URL, site, exit code, and reason for each failure.
    - Separates failed log entries with a blank line.
    - Logs final statistics to .\Logs\Results.log.
    - Displays final statistics in the terminal.
    - Reports successful, failed, relocated, and cleaned URL counts.
    - Appends logs to preserve previous download history.
    - Returns an exit code indicating overall success or failure.

.PARAMETER InputFile
    Required. Text file containing one video URL per line.

.PARAMETER OutputPath
    Optional. Root directory where videos and descriptions are saved.
    Defaults to .\Downloaded\ in the current working directory.
    Site-specific subdirectories are automatically created beneath it.

.PARAMETER Username
    Optional. Instagram username.

.PARAMETER Password
    Optional. Instagram password.

.PARAMETER Browser
    Optional. Browser from which authentication cookies are retrieved.

    Supported browsers include:
        brave, chrome, chromium, edge, firefox, opera, safari, vivaldi, whale

    Supports browser profiles, such as "chrome:Profile 1".
    Firefox is recommended on Windows due to Chromium cookie encryption.

.PARAMETER CookiesFile
    Optional. Path to an exported Netscape-format cookies.txt file.
    Supports relative and absolute file paths.

    Authentication priority:
        1. CookiesFile
        2. Browser
        3. Username/Password (Instagram only)
        4. Anonymous

.PARAMETER CleanInput
    Optional switch. Removes each successfully processed URL from the
    original input file immediately after downloading or relocating it.

    When processing completes, only failed URLs remain, along with
    any original blank lines and comments.

    Previously downloaded videos successfully skipped by yt-dlp
    are also removed from the input file.

    If omitted, the input file remains unchanged.

.PARAMETER NoRelocate
    Optional switch. Disables searching for and relocating existing
    downloads from other directories within the output directory.

    By default, automatic relocation is enabled.

    Disabling relocation also avoids additional metadata requests
    to the video hosting website.

.PARAMETER Quiet
    Optional switch. Reduces the verbosity of yt-dlp output.

    Passes the following arguments to yt-dlp:
        --quiet
        --progress

    Suppresses most informational messages while retaining download
    progress, warnings, and errors.

    Does not affect the script's own status messages, relocation
    messages, failure logging, or final results.

    Single-line progress handling is enabled in both normal and
    quiet modes.

    If omitted, normal yt-dlp verbosity is used.

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -OutputPath "D:\Videos"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser brave

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser chrome

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser edge

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser "chrome:Profile 1"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "C:\Cookies\instagram.txt"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Username "MyUser" -Password "MyPassword"

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CleanInput

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -CleanInput

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt" -CleanInput

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -NoRelocate

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Quiet

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -Quiet

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt" -CleanInput -Quiet

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -CleanInput -NoRelocate -Quiet

.EXAMPLE
    .\"Batch Download Videos.ps1" -InputFile "URLs.txt" -OutputPath "D:\Videos" -CookiesFile "cookies.txt" -CleanInput -Quiet

.NOTES
    Requirements:
    - yt-dlp installed and available in Windows PATH.
    - FFmpeg installed and available in Windows PATH for merging streams.
    - When using browser cookies, be logged into the respective website.
    - When using CookiesFile, the file must use Netscape cookie format.

    Filename format:
        Video Title [VideoID].mp4
        Video Title [VideoID].description

    Additional notes:
    - Some browsers may need to be completely closed before cookie extraction.
    - Chromium-based browsers may encounter DPAPI encryption errors.
    - Firefox is recommended for browser-based authentication on Windows.
    - Direct Instagram username/password authentication may not be supported.
    - Command-line passwords may be exposed in terminal history and process arguments.
    - Exported cookie files contain sensitive authentication information.
    - yt-dlp may update the supplied cookies file during use.
    - Previously downloaded videos count as successful when skipped by yt-dlp.
    - Relocated videos count as successful downloads.
    - Log directories are relative to the current working directory,
      not the script's directory.
    - Site directories are determined from the original URL's hostname.
    - Common alternate domains are mapped to their primary site name.
    - Unrecognized websites are assigned a directory based on their hostname.
    - Failed downloads may leave an empty site directory.
    - Empty directories are not automatically removed.
    - CleanInput permanently modifies the original input file.
    - CleanInput preserves comments and blank lines.
    - CleanInput rewrites the input file using UTF-8 encoding with BOM.
    - Don't modify the input file externally while CleanInput is active.
    - Input file replacement uses Move-Item for Windows compatibility.
    - Relocation may require an additional metadata request.
    - Legacy filenames cannot always be reliably associated with a video.
    - Generic legacy filenames, such as "Video by username", are excluded
      from filename-only relocation to prevent incorrect matches.
    - Multi-video posts are downloaded normally rather than relocated.
    - Quiet mode does not suppress error capture or failure logging.
    - Progress updates use carriage returns to overwrite the current line.
    - No artificial progress refresh interval is imposed.
    - Single-line progress works best in a standard interactive terminal.

    Exit codes:
    - 0: All downloads successful.
    - 1: One or more downloads failed, or initialization failed.
    - 2: One or more input file cleanup operations failed.
#>

param (
    [Parameter(Mandatory = $true)]
    [string]$InputFile,

    [string]$OutputPath = (Join-Path (Get-Location).Path "Downloaded"),

    [string]$Username = "",
    [string]$Password = "",
    [string]$Browser = "",
    [string]$CookiesFile = "",

    [switch]$CleanInput,
    [switch]$NoRelocate,
    [switch]$Quiet
)

# -- FUNCTIONS ---------------------------------------------------------------

function Get-SiteName {
    param (
        [string]$URL
    )

    try {
        $URI = [System.Uri]$URL

        if (!$URI.IsAbsoluteUri -or $URI.Scheme -notin @("http", "https")) {
            return "unknown"
        }

        $Domain = $URI.Host.ToLowerInvariant()

        # Map alternate domains and subdomains to their primary site names.
        $SiteMap = @{
            "instagram.com"       = "instagram"
            "instagr.am"          = "instagram"
            "youtube.com"         = "youtube"
            "youtu.be"            = "youtube"
            "youtube-nocookie.com" = "youtube"
            "facebook.com"        = "facebook"
            "fb.com"              = "facebook"
            "fb.watch"            = "facebook"
            "tiktok.com"          = "tiktok"
            "twitter.com"         = "twitter"
            "x.com"               = "twitter"
            "reddit.com"          = "reddit"
            "redd.it"             = "reddit"
            "vimeo.com"           = "vimeo"
            "dailymotion.com"     = "dailymotion"
            "dai.ly"              = "dailymotion"
            "twitch.tv"           = "twitch"
            "rumble.com"          = "rumble"
            "bitchute.com"        = "bitchute"
            "soundcloud.com"      = "soundcloud"
            "pinterest.com"       = "pinterest"
            "pin.it"              = "pinterest"
            "threads.net"         = "threads"
            "threads.com"         = "threads"
            "snapchat.com"        = "snapchat"
            "vk.com"              = "vk"
            "odysee.com"          = "odysee"
            "streamable.com"      = "streamable"
            "bilibili.com"        = "bilibili"
            "b23.tv"              = "bilibili"
            "kick.com"            = "kick"
            "archive.org"         = "archive"
            "imgur.com"           = "imgur"
            "giphy.com"           = "giphy"
            "9gag.com"            = "9gag"
        }

        foreach ($Key in $SiteMap.Keys) {
            if ($Domain -eq $Key -or $Domain.EndsWith(".$Key")) {
                return $SiteMap[$Key]
            }
        }

        # Fall back to the domain name for unlisted websites.
        $Domain = $Domain -replace '^(www\d*|m|mobile)\.', ''
        $Parts = $Domain.Split(".")

        if ($Parts.Count -ge 3 -and
            $Parts[-1].Length -eq 2 -and
            $Parts[-2] -in @("co", "com", "net", "org")) {

            $SiteName = $Parts[-3]
        }
        elseif ($Parts.Count -ge 2) {
            $SiteName = $Parts[-2]
        }
        else {
            $SiteName = $Domain
        }

        # Remove characters unsuitable for Windows directory names.
        $SiteName = $SiteName -replace '[^a-z0-9_-]', '_'

        if ($SiteName -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') {
            $SiteName = "_$SiteName"
        }

        if ([string]::IsNullOrWhiteSpace($SiteName)) {
            return "unknown"
        }

        return $SiteName
    }
    catch {
        return "unknown"
    }
}

function Get-ExistingVideos {
    param (
        [string]$RootPath
    )

    $VideoExtensions = @(
        ".mp4", ".mkv", ".webm", ".mov",
        ".avi", ".m4v", ".flv", ".wmv",
        ".mpg", ".mpeg", ".ts", ".3gp",
        ".ogv", ".asf"
    )

    Get-ChildItem -LiteralPath $RootPath -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Extension.ToLowerInvariant() -in $VideoExtensions -and
            $_.BaseName -notmatch '\.f(?:\d+|dash-.+)$' -and
            $_.Length -gt 0
        }
}

function Move-ExistingDownload {
    param (
        [System.IO.FileInfo[]]$ExistingFiles,
        [string]$DestinationPath,
        [string]$VideoID,
        [string]$ExpectedFilename
    )

    if ([string]::IsNullOrWhiteSpace($ExpectedFilename)) {
        return $false
    }

    $ExpectedName = [System.IO.Path]::GetFileNameWithoutExtension(
        $ExpectedFilename
    )

    $LegacyName = $ExpectedName

    if (![string]::IsNullOrWhiteSpace($VideoID)) {
        $LegacyName = $ExpectedName -replace (
            '\s*\[' + [regex]::Escape($VideoID) + '\]$'
        ), ''
    }

    $VideoMatches = @()

    # Prefer matching explicitly embedded video IDs.
    if (![string]::IsNullOrWhiteSpace($VideoID)) {
        $VideoMatches = @(
            $ExistingFiles | Where-Object {
                $_.BaseName.EndsWith(
                    "[$VideoID]",
                    [System.StringComparison]::Ordinal
                )
            }
        )
    }

    # Fall back to an exact expected filename match.
    if ($VideoMatches.Count -eq 0) {
        $VideoMatches = @(
            $ExistingFiles | Where-Object {
                $_.BaseName -eq $ExpectedName
            }
        )
    }

    # Support legacy filenames without video IDs.
    # Exclude generic titles that could identify several unrelated videos.
    if ($VideoMatches.Count -eq 0 -and
        $LegacyName -ne $ExpectedName -and
        $LegacyName -notmatch '^(Video by |Instagram video|Untitled$|Video$)') {

        $VideoMatches = @(
            $ExistingFiles | Where-Object {
                $_.BaseName -eq $LegacyName
            }
        )
    }

    # Avoid relocating files when multiple matches exist.
    if ($VideoMatches.Count -gt 1) {
        Write-Host "Relocation skipped: multiple matching videos found." `
            -ForegroundColor Yellow

        return $false
    }

    if ($VideoMatches.Count -eq 0) {
        return $false
    }

    $Video = $VideoMatches[0]

    # Determine the new filename, including the video ID.
    $NewBaseName = $ExpectedName

    $NewVideoPath = Join-Path $DestinationPath (
        $NewBaseName + $Video.Extension
    )

    # Already in the correct directory with the correct filename.
    if ($Video.FullName -eq $NewVideoPath) {
        return $false
    }

    # Include the video and its accompanying description files.
    $FilesToMove = @(
        Get-ChildItem -LiteralPath $Video.DirectoryName -File -ErrorAction Stop |
            Where-Object {
                $_.FullName -eq $Video.FullName -or
                $_.Name -eq "$($Video.BaseName).description" -or
                $_.Name -eq "$($Video.BaseName).txt.description"
            }
    )

    $MovePlan = @()

    foreach ($File in $FilesToMove) {
        if ($File.FullName -eq $Video.FullName) {
            $Destination = Join-Path $DestinationPath (
                $NewBaseName + $File.Extension
            )
        }
        else {
            $Destination = Join-Path $DestinationPath (
                $NewBaseName + ".description"
            )
        }

        if ($File.FullName -eq $Destination) {
            continue
        }

        if (Test-Path -LiteralPath $Destination) {
            Write-Host "Relocation skipped: destination already exists." `
                -ForegroundColor Yellow

            return $false
        }

        if ($Destination -in @($MovePlan | ForEach-Object { $_.Destination })) {
            Write-Host "Relocation skipped: conflicting description files." `
                -ForegroundColor Yellow

            return $false
        }

        $MovePlan += @{
            Original = $File.FullName
            Destination = $Destination
        }
    }

    $MovedFiles = @()

    try {
        foreach ($Item in $MovePlan) {
            Move-Item -LiteralPath $Item.Original `
                -Destination $Item.Destination `
                -ErrorAction Stop

            $MovedFiles += $Item
        }

        Write-Host "Existing download relocated:" -ForegroundColor Green
        Write-Host "  From: $($Video.DirectoryName)" -ForegroundColor DarkGreen
        Write-Host "  To:   $DestinationPath" -ForegroundColor DarkGreen

        foreach ($Item in $MovedFiles) {
            Write-Host "  File: $([System.IO.Path]::GetFileName($Item.Destination))" `
                -ForegroundColor DarkGreen
        }

        return $true
    }
    catch {
        Write-Host "Relocation failed: $_" -ForegroundColor Yellow

        # Attempt to roll back any files already moved.
        foreach ($Item in $MovedFiles) {
            try {
                Move-Item -LiteralPath $Item.Destination `
                    -Destination $Item.Original `
                    -ErrorAction Stop
            }
            catch {
                Write-Warning "Unable to restore: $($Item.Destination)"
            }
        }

        return $false
    }
}

function Remove-CompletedURL {
    param (
        [string]$FilePath,
        [string]$URL
    )

    # Read the current contents, preserving comments and blank lines.
    $Lines = @(Get-Content -LiteralPath $FilePath -ErrorAction Stop)

    $RemainingLines = @(
        foreach ($Line in $Lines) {
            if ($Line.Trim() -cne $URL) {
                $Line
            }
        }
    )

    # No matching URL remains in the input file.
    if ($RemainingLines.Count -eq $Lines.Count) {
        return
    }

    # Write to a temporary file before replacing the original.
    $TempFile = "$FilePath.$([Guid]::NewGuid().ToString('N')).tmp"

    try {
        [System.IO.File]::WriteAllLines(
            $TempFile,
            [string[]]$RemainingLines,
            [System.Text.UTF8Encoding]::new($true)
        )

        # Avoid File.Replace() compatibility issues with Windows PowerShell.
        Move-Item -LiteralPath $TempFile `
            -Destination $FilePath `
            -Force `
            -ErrorAction Stop
    }
    finally {
        if (Test-Path -LiteralPath $TempFile) {
            Remove-Item -LiteralPath $TempFile `
                -Force `
                -ErrorAction SilentlyContinue
        }
    }
}

# -- INITIALIZATION ----------------------------------------------------------

$CurrentPath = (Get-Location).Path
$LogPath = Join-Path $CurrentPath "Logs"
$ErrorLog = Join-Path $LogPath "Failed.log"
$ResultsLog = Join-Path $LogPath "Results.log"

# -- VALIDATION --------------------------------------------------------------

if (!(Get-Command yt-dlp -ErrorAction SilentlyContinue)) {
    Write-Error "yt-dlp wasn't found in Windows PATH."
    exit 1
}

if (!(Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Warning "FFmpeg wasn't found in Windows PATH."
    Write-Warning "Downloading separate video and audio streams may fail."
}

if (!(Test-Path -LiteralPath $InputFile -PathType Leaf)) {
    Write-Error "Input file not found: $InputFile"
    exit 1
}

$InputFile = (Resolve-Path -LiteralPath $InputFile).ProviderPath

# Validate optional cookies file.
if ($CookiesFile -ne "") {
    if (!(Test-Path -LiteralPath $CookiesFile -PathType Leaf)) {
        Write-Error "Cookies file not found: $CookiesFile"
        exit 1
    }

    $CookiesFile = (Resolve-Path -LiteralPath $CookiesFile).ProviderPath
}

# -- CREATE DIRECTORIES ------------------------------------------------------

try {
    if (!(Test-Path -LiteralPath $OutputPath -PathType Container)) {
        New-Item -ItemType Directory `
            -Path $OutputPath `
            -Force `
            -ErrorAction Stop | Out-Null
    }

    if (!(Test-Path -LiteralPath $LogPath -PathType Container)) {
        New-Item -ItemType Directory `
            -Path $LogPath `
            -Force `
            -ErrorAction Stop | Out-Null
    }

    $OutputPath = (Resolve-Path -LiteralPath $OutputPath -ErrorAction Stop).ProviderPath
}
catch {
    Write-Error "Unable to initialize directories: $_"
    exit 1
}

# -- READ URL LIST -----------------------------------------------------------

try {
    $URLs = @(
        Get-Content -LiteralPath $InputFile -ErrorAction Stop |
            ForEach-Object {
                $_.Trim()
            } |
            Where-Object {
                $_ -ne "" -and !($_.StartsWith("#"))
            }
    )
}
catch {
    Write-Error "Unable to read input file: $_"
    exit 1
}

# -- INITIALIZE COUNTERS -----------------------------------------------------

$Success = 0
$Failed = 0
$Processed = 0
$Relocated = 0
$Cleaned = 0
$CleanupFailed = 0
$StartTime = Get-Date

$CleanInputStatus = if ($CleanInput) {
    "Enabled"
}
else {
    "Disabled"
}

$RelocationStatus = if ($NoRelocate) {
    "Disabled"
}
else {
    "Enabled"
}

$VerbosityStatus = if ($Quiet) {
    "Quiet (with progress)"
}
else {
    "Normal"
}

# -- AUTHENTICATION INFORMATION ----------------------------------------------

$AuthMethod = "Anonymous"

if ($CookiesFile -ne "") {
    $AuthMethod = "Cookies file ($CookiesFile)"
}
elseif ($Browser -ne "") {
    $AuthMethod = "Browser cookies ($Browser)"
}
elseif ($Username -ne "" -or $Password -ne "") {
    $AuthMethod = "Username/password (Instagram only)"
}

Write-Host "`nURLs found:     $($URLs.Count)" -ForegroundColor Cyan
Write-Host "Input file:     $InputFile" -ForegroundColor Cyan
Write-Host "Output path:    $OutputPath" -ForegroundColor Cyan
Write-Host "Log path:       $LogPath" -ForegroundColor Cyan
Write-Host "Authentication: $AuthMethod" -ForegroundColor Cyan
Write-Host "Clean input:    $CleanInputStatus" -ForegroundColor Cyan
Write-Host "Relocation:     $RelocationStatus" -ForegroundColor Cyan
Write-Host "Verbosity:      $VerbosityStatus" -ForegroundColor Cyan

# -- DOWNLOAD VIDEOS ---------------------------------------------------------

foreach ($URL in $URLs) {
    $Processed++

    # Determine the site's output directory.
    $SiteName = Get-SiteName -URL $URL
    $SiteOutputPath = Join-Path $OutputPath $SiteName

    Write-Host "`n[$Processed/$($URLs.Count)] Downloading: $URL" `
        -ForegroundColor Cyan

    Write-Host "Site:        $SiteName" -ForegroundColor DarkCyan
    Write-Host "Destination: $SiteOutputPath" -ForegroundColor DarkCyan

    $ErrorMessages = @()
    $ExitCode = 1
    $WasRelocated = $false

    # Initialize single-line progress state.
    $ProgressActive = $false
    $PreviousProgressLength = 0

    try {
        # Create the site directory only when processing a URL from that site.
        if (!(Test-Path -LiteralPath $SiteOutputPath -PathType Container)) {
            New-Item -ItemType Directory `
                -Path $SiteOutputPath `
                -Force `
                -ErrorAction Stop | Out-Null
        }

        $SiteOutputPath = (Resolve-Path -LiteralPath $SiteOutputPath).ProviderPath

        # Build yt-dlp arguments.
        $YtArgs = @(
            "--format", "bestvideo*+bestaudio/best"
            "--write-description"
            "--windows-filenames"
            "--no-playlist"
            "--continue"
            "--no-overwrites"
            "--paths", $SiteOutputPath
            "--output", "%(title)s [%(id)s].%(ext)s"
        )

        # Exported cookies file authentication.
        if ($CookiesFile -ne "") {
            $YtArgs += @("--cookies", $CookiesFile)
        }

        # Browser cookie authentication.
        elseif ($Browser -ne "") {
            $YtArgs += @("--cookies-from-browser", $Browser)
        }

        # Instagram credential authentication.
        elseif ($SiteName -eq "instagram") {
            if ($Username -ne "") {
                $YtArgs += @("--username", $Username)
            }

            if ($Password -ne "") {
                $YtArgs += @("--password", $Password)
            }
        }

        # -- CHECK FOR EXISTING DOWNLOADS ------------------------------------

        if (!$NoRelocate) {
            $ExistingFiles = @(Get-ExistingVideos -RootPath $OutputPath)

            $RelocationCandidates = @(
                $ExistingFiles | Where-Object {
                    $_.DirectoryName -ne $SiteOutputPath -or
                    $_.BaseName -notmatch '\[[^\]]+\]$'
                }
            )

            if ($RelocationCandidates.Count -gt 0) {
                Write-Host "Checking for existing downloads..." `
                    -ForegroundColor DarkCyan

                # Retrieve metadata without downloading the video.
                $ProbeArgs = $YtArgs + @(
                    "--simulate"
                    "--dump-single-json"
                    "--no-write-description"
                    "--", $URL
                )

                try {
                    $MetadataJSON = & yt-dlp @ProbeArgs 2>$null
                    $ProbeExitCode = $LASTEXITCODE

                    if ($ProbeExitCode -eq 0 -and $MetadataJSON) {
                        $Metadata = ($MetadataJSON -join "`n") |
                            ConvertFrom-Json -ErrorAction Stop

                        # Multi-video posts are downloaded normally.
                        if (!$Metadata.entries -and $Metadata._filename) {
                            $WasRelocated = Move-ExistingDownload `
                                -ExistingFiles $ExistingFiles `
                                -DestinationPath $SiteOutputPath `
                                -VideoID $Metadata.id `
                                -ExpectedFilename $Metadata._filename
                        }
                    }
                }
                catch {
                    Write-Host "Unable to inspect existing downloads: $_" `
                        -ForegroundColor Yellow
                }
            }
        }

        # -- EXECUTE DOWNLOAD ------------------------------------------------

        if ($WasRelocated) {
            $Relocated++
            $ExitCode = 0
        }
        else {
            # Optional reduced verbosity while retaining download progress.
            if ($Quiet) {
                $YtArgs += @(
                    "--quiet"
                    "--progress"
                )
            }

            # Produce individual progress records for PowerShell to handle.
            $YtArgs += @(
                "--newline"
                "--no-colors"
            )

            # Append the URL to the arguments.
            $YtArgs += @("--", $URL)

            # Execute yt-dlp and process its live output.
            & yt-dlp @YtArgs 2>&1 | ForEach-Object {

                $IsErrorRecord = $_ -is [System.Management.Automation.ErrorRecord]

                # Extract the actual text from native stderr records.
                if ($IsErrorRecord) {
                    $Line = $_.Exception.Message
                }
                else {
                    $Line = [string]$_
                }

                # Remove any embedded carriage returns or ANSI sequences.
                $Line = $Line -replace '\r', ''
                $Line = $Line -replace '\x1B\[[0-?]*[ -/]*[@-~]', ''

                # Ignore empty output lines.
                if (![string]::IsNullOrWhiteSpace($Line)) {

                    # Detect download percentage updates.
                    $IsProgress = $Line -match '^\s*\[download\]\s+(?:\d+(?:\.\d+)?%|Unknown%)'

                    # Detect the final completed-download message.
                    $IsProgressComplete = $Line -match '^\s*\[download\]\s+100(?:\.0+)?%.*\sin\s+\d+:\d+'

                    if ($IsProgress) {

                        # Prevent long progress lines from wrapping.
                        try {
                            $ConsoleWidth = $Host.UI.RawUI.WindowSize.Width - 1

                            if ($ConsoleWidth -gt 0 -and $Line.Length -gt $ConsoleWidth) {
                                $Line = $Line.Substring(0, $ConsoleWidth)
                            }
                        }
                        catch {
                            # Continue without width limiting if unavailable.
                        }

                        # Pad shorter updates to erase remaining old text.
                        $DisplayLength = [Math]::Max(
                            $PreviousProgressLength,
                            $Line.Length
                        )

                        $DisplayLine = $Line.PadRight($DisplayLength)

                        # Overwrite the previous progress line.
                        Write-Host "`r$DisplayLine" -NoNewline

                        $PreviousProgressLength = $Line.Length
                        $ProgressActive = $true

                        # Finalize the line when a stream finishes downloading.
                        if ($IsProgressComplete) {
                            Write-Host ""
                            $ProgressActive = $false
                            $PreviousProgressLength = 0
                        }
                    }
                    else {
                        # Finish the active progress line before other output.
                        if ($ProgressActive) {
                            Write-Host ""
                            $ProgressActive = $false
                            $PreviousProgressLength = 0
                        }

                        # Handle actual errors and warnings separately.
                        if ($Line -match '^\s*ERROR:') {
                            Write-Host $Line -ForegroundColor Red
                            $ErrorMessages += $Line
                        }
                        elseif ($Line -match '^\s*WARNING:') {
                            Write-Host $Line -ForegroundColor Yellow
                            $ErrorMessages += $Line
                        }
                        elseif ($IsErrorRecord) {
                            Write-Host $Line
                            $ErrorMessages += $Line
                        }
                        else {
                            Write-Host $Line
                        }
                    }
                }
            }

            $ExitCode = $LASTEXITCODE
        }
    }
    catch {
        $ErrorMessages += $_.Exception.Message
        $ExitCode = 1
    }
    finally {
        # Ensure subsequent messages begin on a new line.
        if ($ProgressActive) {
            Write-Host ""
            $ProgressActive = $false
            $PreviousProgressLength = 0
        }
    }

    # -- PROCESS DOWNLOAD RESULTS -------------------------------------------

    if ($ExitCode -eq 0) {
        $Success++

        if ($WasRelocated) {
            Write-Host "Relocation successful." -ForegroundColor Green
        }
        else {
            Write-Host "Download successful." -ForegroundColor Green
        }

        # Remove the successfully processed URL from the input file.
        if ($CleanInput) {
            try {
                Remove-CompletedURL -FilePath $InputFile -URL $URL
                $Cleaned++

                Write-Host "URL removed from input file." `
                    -ForegroundColor DarkGreen
            }
            catch {
                $CleanupFailed++

                Write-Host "Unable to remove URL from input file: $_" `
                    -ForegroundColor Yellow

                $CleanupLogEntry = @"
Date:      $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
URL:       $URL
Site:      $SiteName
Type:      Input file cleanup failure
Reason:    $($_.Exception.Message)

"@

                Add-Content -LiteralPath $ErrorLog `
                    -Value $CleanupLogEntry `
                    -Encoding UTF8
            }
        }
    }
    else {
        $Failed++

        Write-Host "Download failed: $URL" -ForegroundColor Red

        # Compile failure reason.
        $Reason = if ($ErrorMessages.Count -gt 0) {
            $ErrorMessages -join "`r`n"
        }
        else {
            "Unknown error (exit code: $ExitCode)"
        }

        # Write failure details to the log.
        $LogEntry = @"
Date:      $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
URL:       $URL
Site:      $SiteName
Exit code: $ExitCode
Reason:    $Reason

"@

        Add-Content -LiteralPath $ErrorLog `
            -Value $LogEntry `
            -Encoding UTF8
    }
}

# -- FINAL RESULTS -----------------------------------------------------------

$EndTime = Get-Date
$Elapsed = $EndTime - $StartTime

$Results = @"

========================================
           DOWNLOAD RESULTS
========================================
Started:          $StartTime
Finished:         $EndTime
Elapsed:          $($Elapsed.ToString("d\.hh\:mm\:ss"))

Successful:       $Success
  Relocated:      $Relocated
  Other success:  $($Success - $Relocated)
Failed:           $Failed
Total processed:  $Processed

Relocation:       $RelocationStatus
Clean input:      $CleanInputStatus
URLs cleaned:     $Cleaned
Cleanup failures: $CleanupFailed
Verbosity:        $VerbosityStatus

Authentication:   $AuthMethod
Input file:       $InputFile
Output path:      $OutputPath
Log path:         $LogPath
========================================

"@

Write-Host $Results -ForegroundColor Cyan

Add-Content -LiteralPath $ResultsLog `
    -Value $Results `
    -Encoding UTF8

# -- EXIT --------------------------------------------------------------------

if ($CleanupFailed -gt 0) {
    exit 2
}

if ($Failed -gt 0) {
    exit 1
}

exit 0