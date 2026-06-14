# BreskulPeak Website - Migration from Webflow

This project contains the migrated BreskulPeak.com website, originally built on Webflow.

## Setup

Since terminal commands aren't working in this environment, you need to run the download script manually:

### Step 1: Download Assets
Open PowerShell and run:
```powershell
cd c:\Users\cody\workspae\website
powershell -ExecutionPolicy Bypass -File download_assets.ps1
```

### Step 2: Local Preview
You can open `index.html` directly in your browser, or use a local server:
```powershell
npx -y serve .
```

### Step 3: Deploy to GitHub Pages
1. Create a new GitHub repository
2. Push all files to the `main` branch
3. Go to Settings → Pages → Source: Deploy from branch → main → / (root)
4. Your site will be live at `https://yourusername.github.io/repository-name/`

### Step 4: Custom Domain
1. In GitHub Pages settings, add `breskulpeak.com` as custom domain
2. Update your domain's DNS:
   - A records pointing to GitHub's IPs:
     - 185.199.108.153
     - 185.199.109.153
     - 185.199.110.153
     - 185.199.111.153
   - CNAME record: `www` → `yourusername.github.io`

## Structure
```
├── index.html          # Homepage
├── stake/index.html    # Stake page
├── privacy/index.html  # Privacy policy
├── partners/           # Partner detail pages
├── css/                # Stylesheets
├── js/                 # JavaScript files
├── assets/             # Images, videos, icons
├── CNAME               # GitHub Pages custom domain
└── .nojekyll           # Disable Jekyll processing
```
