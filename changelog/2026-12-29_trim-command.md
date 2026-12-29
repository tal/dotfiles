# Add the `trim` image command

## Added
- `dot_config/bin/executable_trim` → `~/.config/bin/trim` (already on PATH via `private_dot_zshrc`).
- `trim <image>...` writes `<name>.trimmed.<ext>` next to each input and prints the size before and after. Needs ImageMagick (`magick`).
- Images with transparency are cropped to the box of pixels more opaque than `TRIM_ALPHA` (default 5%). Images without it use `magick -trim` against the corner color with `TRIM_FUZZ` (default 5%).
- Files with no extension get one from their real format (e.g. a WebP saved as `otter-thumbs-up` becomes `otter-thumbs-up.trimmed.webp`).

## Decisions and corrections
- Plain `magick -trim` did nothing on AI-generated images: their "empty" edges hold faint pixels at 0.4–1.2% opacity, so ImageMagick sees no uniform border. Cropping on an alpha threshold fixes that.
- A 1% cutoff was first tried and still kept ~240px of blank space above the otter, whose haze reached 1.17% opacity. Raised the default to 5%; nothing under 5% opacity is visible.
- First version broke on `"$src[0]"`: zsh reads that as an array subscript. Changed to `"${src}[0]"` (the `[0]` picks the first frame for ImageMagick).
- The request said `.trimed.`; used the spelling `.trimmed.`.

## Tested
- `~/Downloads/otter-thumbs-up` (WebP, 1024×1024) → `otter-thumbs-up.trimmed.webp`, 872×607, checked visually.
- A Gemini PNG, 2048×2048 → 1708×1751, matching the crop done by hand earlier.
- A JPEG with no alpha (red box on white) → cropped to the box; a missing file prints an error and exits 1.

## Follow-up: `--square` for Slack emoji
- Tal uploaded `otter-thumbs-up.trimmed.webp` (872×607) as a Slack emoji and it looked untrimmed and off-center. The file was cropped correctly; Slack shows every emoji inside a square, so a wide image gets empty bands and renders small.
- Added `--square` (`-s`): crops as before, then pads to max(w,h) square with the content centered, on a transparent background (corner color for images without alpha). Default output stays a tight crop.
- Output now drops metadata (`-strip`). The otter carried a 6 KB EXIF chunk from the image generator.
- Tested: `trim --square otter-thumbs-up` → 872×872, content box 872×607 at y=132 (132px above, 133px below). JPEG box test → 81×71 tight, 81×81 with `-s`.

## Follow-up: keep the aspect ratio by default, `--tight` for the tightest crop
- Tal asked for the default to keep the aspect ratio. The crop is now padded back to the original image's W:H ratio (smallest such canvas that fits the content), centered. Square images stay square. (`--square` was briefly removed as redundant, then restored at Tal's request.)
- `--tight` (`-t`) gives the old behaviour: the tightest crop, any shape.
- Tested: high-res otter 1024×1024 → 930×930 default, 930×546 with `--tight`. 300×200 JPEGs → 107×71 and 261×174 (both 3:2) by default, 261×21 with `-t`.
- `--square` (`-s`) kept: pads to a 1:1 canvas whatever the original shape. Tested on a 300×200 image with a wide stripe: default 261×174, `-t` 261×21, `-s` 261×261.
