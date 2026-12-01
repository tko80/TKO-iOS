# TKO iOS GitHub Build

## Repository layout (important)

The repository root must contain `project.yml`, `TKO/`, and `.github/` directly:

```text
project.yml
TKO/
  App/
  Assets.xcassets/
  WebApp/
    index.html
    script.js
    style.css
    night-background.png
.github/
  workflows/
    ios-ipa.yml
```

Do **not** upload the enclosing `TKO-GitHub-Project-Final` folder as one nested folder. Upload the contents inside it to the GitHub repository root.

## Build

Open **Actions → Build TKO iOS IPA → Run workflow**. The workflow checks the four web files in the repository, then XcodeGen copies `TKO/WebApp` into `TKO.app/WebApp` as a folder resource. The workflow fails with a diagnostic listing if `index.html` is not in the app bundle. It also verifies the final IPA contains all four files.

Bundle identifier: `com.tinwinko.tko.ios`  
Minimum iOS: 16.0

This project has not been run on a physical iPhone in this environment. An unsigned IPA still requires signing with Sideloadly before installation.
