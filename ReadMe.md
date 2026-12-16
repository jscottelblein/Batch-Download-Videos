# Batch Download Videos

A Windows PowerShell script that batch downloads videos from a text file using [yt-dlp](https://github.com/yt-dlp/yt-dlp). It supports authentication, automatic site-based organization, existing file relocation, input-list cleanup, and download logging.

## Features

### Downloads and organization

- Reads a text file containing one video URL per line.
- Automatically downloads the highest available video and audio quality using `bestvideo*+bestaudio/best`.
- Saves video captions/descriptions as `.description` files when available. These are posted descriptions, not subtitles or transcripts.
- Includes video IDs in filenames to reduce naming collisions.
- Supports specifying a custom output directory; defaults to `./Downloaded/` in the current working directory.
- Automatically organizes downloads into site-specific subdirectories.
- Only creates site directories when processing URLs from those sites.
- Stores descriptions alongside their respective videos.
- Automatically creates missing output, site, and log directories.
- Skips blank lines and lines beginning with `#`.
- Resumes partially downloaded videos and prevents overwriting existing downloads.
- Prevents downloading entire playlists when an individual video is specified.
- Uses Windows-compatible filenames.
- Continues processing if a download fails.

### Authentication

- Supports optional Instagram username/password authentication, where supported by yt-dlp.
- Supports authentication using browser cookies.
- Supports authentication using an exported Netscape-format `cookies.txt` file.

### Existing downloads and relocation

- Recursively searches the output directory for existing downloads.
- Automatically relocates existing videos into the correct site directory, including their accompanying `.description` files.
- Matches existing files by video ID or exact expected filename.
- Supports legacy filenames without video IDs, except generic titles that cannot reliably identify individual videos.
- Avoids relocating ambiguous matches and prevents overwriting destination files.
- Attempts to roll back partially completed relocations.
- Supports disabling automatic relocation using `-NoRelocate`.

### Input-list cleanup

- Optionally removes successfully processed URLs from the input file using `-CleanInput`.
- Immediately updates the input file after each successful download or relocation.
- Uses temporary files when updating the input file.
- Preserves comments and blank lines.

### Terminal output and logging

- Displays live yt-dlp output in the terminal.
- Displays download progress on a single continuously updating line at yt-dlp's native refresh frequency, without an artificial refresh interval.
- Displays warnings, errors, and other messages on separate lines.
- Supports optional reduced verbosity using `-Quiet`, while retaining progress, warnings, and errors.
- Logs failed downloads to `./Logs/Failed.log`, including the timestamp, URL, site, exit code, and reason for each failure.
- Separates failed log entries with a blank line.
- Records input-file cleanup failures in `Failed.log` as well.
- Logs final statistics to `./Logs/Results.log` and displays them in the terminal.
- Reports successful, failed, relocated, processed, and cleaned URL counts, including cleanup failures.
- Appends logs to preserve previous download history.
- Returns an exit code indicating overall success or failure.

## Requirements

- Windows with PowerShell.
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) installed and available in Windows `PATH`.
- [FFmpeg](https://ffmpeg.org/) installed and available in Windows `PATH` for merging separate video and audio streams.
- When using browser cookies, be logged into the respective website in that browser.
- When using `-CookiesFile`, the file must use Netscape cookie format.

## Input file

Create a text file such as `URLs.txt` containing one video URL per line. Blank lines and comments beginning with `#` are ignored.

## Parameters

| Parameter | Required | Description | Default |
| --- | --- | --- | --- |
| `-InputFile` | Yes | Text file containing one video URL per line. | — |
| `-OutputPath` | No | Root directory for videos and descriptions. Site-specific directories are created beneath it. | `./Downloaded/` |
| `-Username` | No | Instagram username. | None |
| `-Password` | No | Instagram password. | None |
| `-Browser` | No | Browser from which authentication cookies are retrieved. Supports browser profiles. | None |
| `-CookiesFile` | No | Relative or absolute path to an exported Netscape-format cookie file. | None |
| `-CleanInput` | No | Removes successfully processed URLs from the original input file immediately. | Disabled |
| `-NoRelocate` | No | Disables searching for and relocating existing downloads. | Disabled (relocation enabled) |
| `-Quiet` | No | Reduces yt-dlp verbosity while retaining live progress, warnings, and errors. | Disabled (normal verbosity) |

### Authentication priority

If multiple authentication options are supplied, the script uses the following priority:

1. `-CookiesFile`
2. `-Browser`
3. `-Username` and/or `-Password` (Instagram only)
4. Anonymous access

Supported browser identifiers include `brave`, `chrome`, `chromium`, `edge`, `firefox`, `opera`, `safari`, `vivaldi`, and `whale`. Availability depends on the operating system and yt-dlp installation; Safari is not a practical option on modern Windows.

Browser profiles can be specified, for example, `-Browser "chrome:Profile 1"`. Firefox is recommended on Windows because Chromium-based browsers may encounter cookie database locking or DPAPI encryption errors.

### CleanInput

When enabled, `-CleanInput` removes each successfully processed URL immediately after downloading or relocating it. Previously downloaded videos that yt-dlp successfully skips are also removed. Once processing completes, only failed URLs remain, along with original blank lines and comments, provided cleanup operations succeed. If omitted, the input file remains unchanged.

### NoRelocate

Automatic relocation is enabled by default. Use `-NoRelocate` to disable searching for and relocating existing downloads from other directories within the output directory. This also avoids the additional metadata requests used for relocation.

### Quiet

Passes the following arguments to yt-dlp:

```text
--quiet
--progress
```

Suppresses most informational messages while retaining download progress, warnings, and errors. It does not affect the script's own status messages, relocation messages, failure logging, or final results. Single-line progress handling is enabled in both normal and quiet modes.

## Usage examples

Run the script from PowerShell. All relative paths are based on the current working directory.

### Basic usage

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt"
```

### Custom output directory

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -OutputPath "D:\Videos"
```

### Browser authentication

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser brave
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser chrome
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser edge
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser "chrome:Profile 1"
```

### Exported cookie file authentication

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt"
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "C:\Cookies\instagram.txt"
```

### Instagram username/password authentication

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Username "MyUser" -Password "MyPassword"
```

### Remove successfully processed URLs

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CleanInput
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -CleanInput
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt" -CleanInput
```

### Disable automatic relocation

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -NoRelocate
```

### Quiet mode

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Quiet
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -Quiet
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -CookiesFile "cookies.txt" -CleanInput -Quiet
```

### Combine options

```powershell
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -Browser firefox -CleanInput -NoRelocate -Quiet
.\"Batch Download Videos.ps1" -InputFile "URLs.txt" -OutputPath "D:\Videos" -CookiesFile "cookies.txt" -CleanInput -Quiet
```

## Output structure

```text
Current Directory/
├── Batch Download Videos.ps1
├── ReadMe.md
├── URLs.txt
├── Downloaded/
│   ├── instagram/
│   │   ├── Video Title [VideoID].mp4
│   │   └── Video Title [VideoID].description
│   └── youtube/
│       ├── Video Title [VideoID].webm
│       └── Video Title [VideoID].description
└── Logs/
    ├── Failed.log
    └── Results.log
```

Site directories are created only when a URL from that site is processed. The example above does not imply that empty directories for every supported website are created automatically. `Failed.log` is created when a failure needs to be logged.

### Filename format

```text
Video Title [VideoID].mp4
Video Title [VideoID].description
```

The actual video extension depends on the selected format; MP4 is only an example.

## Logs

Both logs are stored in `./Logs/` relative to the current working directory, regardless of the selected download output path. Existing logs are appended to rather than overwritten.

### Failed.log

Records download failures and input-file cleanup failures. Download failure entries include the date, URL, site, exit code, and reason. Entries are separated by a blank line.

### Results.log

Records the start and finish times, elapsed time, successful count (including relocated and other successes), failed count, total processed count, relocation status, input cleanup status, URLs cleaned, cleanup failures, verbosity, authentication method, input file, output path, and log path. The same summary is displayed in the terminal.

## Additional notes and limitations

### Authentication and security

- Some browsers may need to be completely closed before cookie extraction.
- Chromium-based browsers may encounter DPAPI encryption errors.
- Firefox is recommended for browser-based authentication on Windows.
- Direct Instagram username/password authentication may not be supported.
- Command-line passwords may be exposed in terminal history and process arguments.
- Exported cookie files contain sensitive authentication information. Protect them like passwords and do not commit them to a repository.
- yt-dlp may update the supplied cookie file during use.

### File handling and relocation

- Previously downloaded videos count as successful when skipped by yt-dlp.
- Relocated videos count as successful downloads.
- Output and log directories are relative to the current working directory by default, not the script's directory.
- Site directories are determined from the original URL's hostname. Common alternate domains are mapped to their primary site name (for example, `youtu.be` to `youtube`).
- Unrecognized websites are assigned a directory based on their hostname.
- Failed downloads may leave an empty site directory. Empty directories are not automatically removed.
- Relocation may require an additional metadata request.
- Legacy filenames cannot always be reliably associated with a video. Filename-only matches may still misidentify unrelated videos with identical titles.
- Generic legacy filenames such as `Video by username` are excluded from filename-only relocation to prevent incorrect matches.
- Multi-video posts are downloaded normally rather than relocated.

### Input-file cleanup

- `-CleanInput` permanently modifies the original input file.
- Comments and blank lines are preserved.
- The input file is rewritten using UTF-8 encoding with a BOM.
- Do not modify the input file externally while `-CleanInput` is active.
- Input-file replacement uses `Move-Item` for Windows compatibility. This does not guarantee atomic replacement.

### Terminal behavior

- Quiet mode does not suppress error capture or failure logging.
- Progress updates use carriage returns to overwrite the current line.
- No artificial progress refresh interval is imposed.
- Single-line progress works best in a standard interactive terminal.
- yt-dlp's native colors are disabled and PowerShell handles color formatting: cyan for status and results, dark cyan for site and destination information, green for success, dark green for cleanup and relocation details, yellow for warnings, red for errors, and the default terminal color for progress and general messages.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | All downloads successful. |
| `1` | One or more downloads failed, or initialization failed. |
| `2` | One or more input-file cleanup operations failed. |

------



### TIPS

My personal command-line that I usually prefer:

`.\"Batch Download Videos.ps1" -InputFile "ToDownload.txt" -CookiesFile "cookies.txt" -CleanInput -Quiet`

To easily get `cookies.txt`, install the extension "[Get Cookies.txt LOCALLY](https://github.com/kairi003/Get-cookies.txt-Locally)".



## License

Copyright (c) 2026 Scott Elblein

This project is licensed under the **PolyForm Noncommercial License 1.0.0**.

- Free for noncommercial use.
- Modification and redistribution are permitted for noncommercial purposes.
- Copyright and required license notices must be retained.
- Commercial use requires separate permission from the copyright holder.
- Provided without warranty or liability.

See the [LICENSE](LICENSE) file for the complete license terms.

SPDX-License-Identifier: `PolyForm-Noncommercial-1.0.0`
