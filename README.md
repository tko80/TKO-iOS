# TKO iOS — repaired GitHub Actions project

This project is reconstructed from the supplied TKO IPA. The original web app files are kept unchanged.

## Important fix

The previous build did not reliably copy the `WebApp` directory into the installed iOS app, causing the “TKO files not found” message. This project now adds `index.html`, `script.js`, `style.css`, and `night-background.png` as four explicit XcodeGen resources. The SwiftUI WKWebView first loads `index.html` from the app bundle root and grants read access to the bundle so its relative CSS, JavaScript, and image paths work.

## Repository layout

Keep `project.yml` at the repository root and the workflow at `.github/workflows/ios-ipa.yml`. Upload the contents of this ZIP (not the containing folder) to the repository root.

## Build

1. Commit all files to the `main` branch.
2. Open Actions → Build TKO iOS IPA → Run workflow.
3. Download the `TKO-unsigned-IPA` artifact from a successful run.
4. Extract the artifact ZIP to get `TKO-unsigned.ipa`.
5. Install/sign it with Sideloadly.

Bundle ID: `com.tinwinko.tko.ios`  
Minimum iOS: 16.0  
The IPA is unsigned and must be signed with Sideloadly.


## WebApp bundle verification

The GitHub Actions workflow explicitly copies the complete `TKO/WebApp/` directory into `Payload/TKO.app/WebApp/` after Xcode build and verifies all four required files in the final IPA. The app loads `WebApp/index.html` from that exact bundle path.
