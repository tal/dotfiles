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
