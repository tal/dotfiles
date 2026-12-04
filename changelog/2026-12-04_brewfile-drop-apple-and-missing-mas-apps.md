# Brewfile: drop Apple apps and App Store apps that no longer resolve

## Why
- `chezmoi apply` stopped because `brew bundle` failed in `run_onchange_5-update_packages.sh`. `mas` couldn't find Keynote (409183694) or StopTheMadness (1376402589).

## Removed
| App | ID | Reason |
|---|---|---|
| Developer | 640199958 | Apple app |
| GarageBand | 682658836 | Apple app |
| Keynote | 409183694 | Apple app; also "No apps found" in mas |
| TestFlight | 899247664 | Apple app |
| Transporter | 1450874784 | Apple app |
| StopTheMadness | 1376402589 | "No apps found in the App Store" in mas |

## Still failing (not changed)
- `swiftlint` needs the full Xcode app. Installing just the Command Line Tools isn't enough.
