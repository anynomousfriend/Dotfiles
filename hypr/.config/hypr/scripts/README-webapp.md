# Web App Creator Script

## Description
This script allows you to easily create Chrome/Chromium web app shortcuts that appear in wofi.

## Location
`~/.config/hypr/scripts/add-webapp.sh`

## Usage

Simply run the script:
```bash
~/.config/hypr/scripts/add-webapp.sh
```

The script will interactively ask you for:
1. **App Name**: The display name for your web app (e.g., "YouTube Music")
2. **App URL**: The full URL of the web app (e.g., "https://music.youtube.com")
3. **Logo**: Either a URL or local file path to an image
   - URL: `https://example.com/logo.png`
   - File path: `/home/user/Downloads/logo.png` or `~/Pictures/icon.svg`
   - Supported formats: png, jpg, jpeg, svg, ico, webp, gif

## Features

- ✅ Automatically downloads the logo from the provided URL
- ✅ Creates a `.desktop` file in `~/.local/share/applications/`
- ✅ Stores icons in `~/Pictures/webapp-icons/`
- ✅ Automatically converts images to PNG for better compatibility (if ImageMagick is installed)
- ✅ Makes the app searchable and launchable from wofi
- ✅ Opens the web app in a standalone Chrome window (no browser UI)
- ✅ Validates URLs and adds https:// if missing

## Examples

### Example 1: Gmail (with URL)
```
App name: Gmail
URL: https://mail.google.com
Logo: https://ssl.gstatic.com/ui/v1/icons/mail/rfr/gmail.ico
```

### Example 2: ChatGPT (with local file)
```
App name: ChatGPT
URL: https://chat.openai.com
Logo: ~/Downloads/chatgpt-icon.png
```

### Example 3: Notion (with URL)
```
App name: Notion
URL: https://notion.so
Logo: https://www.notion.so/images/logo-ios.png
```

## Requirements

- Google Chrome, Chromium, or Chrome Stable
- `wget` or `curl` (for downloading logos)
- Optional: `imagemagick` (for image conversion)

## File Locations

- Desktop files: `~/.local/share/applications/webapp-*.desktop`
- Icons: `~/Pictures/webapp-icons/`

## Troubleshooting

**App doesn't appear in wofi:**
- Try reopening wofi
- Run: `update-desktop-database ~/.local/share/applications/`

**Logo doesn't download:**
- Make sure the logo URL is a direct link to an image file
- Try right-clicking the logo on a website and selecting "Copy image address"
- Alternatively, download the image first and provide the local file path

**Using local files:**
- You can use absolute paths: `/home/user/Pictures/icon.png`
- Or relative to home: `~/Pictures/icon.png`
- Supported formats: png, jpg, jpeg, svg, ico, webp, gif

**Chrome not found:**
- The script will automatically try to find Chrome, Chromium, or Chrome Stable
- If none are found, install one of them
