# ============================================================
# BreskulPeak Partner Page Builder v2
# ============================================================
# Usage: powershell -ExecutionPolicy Bypass -File build-partners.ps1
#
# What it does:
#   1. Reads partners.json
#   2. Uses partners/lava/index.html as the base template
#   3. Generates partners/{slug}/index.html for each partner
#
# How to add a new partner:
#   1. Add entry to partners.json (copy existing block, change values)
#   2. Put icon file in assets/icons/
#   3. Run this script
#
# How to edit a partner:
#   1. Edit the entry in partners.json
#   2. Run this script
# ============================================================

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

# --- Read partners.json ---
$jsonFile = Join-Path $root "partners.json"
if (-not (Test-Path $jsonFile)) {
    Write-Host "ERROR: partners.json not found!" -ForegroundColor Red
    exit 1
}
$data = Get-Content $jsonFile -Raw -Encoding UTF8 | ConvertFrom-Json

# --- Read the Lava template ---
$templateFile = Join-Path $root "partners\lava\index.html"
if (-not (Test-Path $templateFile)) {
    Write-Host "ERROR: Template (partners/lava/index.html) not found!" -ForegroundColor Red
    exit 1
}
$templateRaw = Get-Content $templateFile -Raw -Encoding UTF8

# ===================================================
# TEMPLATE SPLITTING APPROACH
# ===================================================
# Instead of fragile regex on minified HTML, we split
# the template into fixed sections and rebuild with
# partner-specific data injected between them.
# ===================================================

# --- Extract the fixed parts of the template ---

# PART 1: Everything before the <title> tag
$titleStart = $templateRaw.IndexOf('<title>')
$part_before_title = $templateRaw.Substring(0, $titleStart)

# PART 2: Everything from after </style> copyclip to partner-logo-title
# Find the breadcrumb "Lava" text and partner content section
$breadcrumbMarker = '<div class="breadcrumbs-page"><p letters-fade-in-random="" text-split="">'
$breadcrumbIdx = $templateRaw.IndexOf($breadcrumbMarker)

# Get everything from after title replacement point to breadcrumb
$afterTitleContent = '<title>Lava | Staking with Breskulpeak</title>'
$afterTitleIdx = $templateRaw.IndexOf($afterTitleContent) + $afterTitleContent.Length

# Content between title end and first meta description
$metaDescEnd = '</head>'
$headEndIdx = $templateRaw.IndexOf('</head>')

# --- Fixed content sections ---
# Section A: DOCTYPE to just before <title>
# Section B: After last meta/link in <head> to </head><body>... to breadcrumb partner name
# Section C: After partner-links-wrap closing to end of file (contacts + footer + scripts)

# Let's use a simpler but reliable approach: string replacement on known unique strings

# --- SVG Icons for link types ---
$svgGlobe = '<div class="partner-inner-icon"><div class="svg w-embed"><svg width="100%" height="100%" viewBox="0 0 129 128" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M115.168 92.18C119.976 83.566 122.5 73.865 122.5 64C122.5 54.135 119.976 44.4341 115.168 35.82C115.143 35.5399 115.057 35.2686 114.917 35.0248C114.777 34.781 114.585 34.5705 114.356 34.408C107.871 23.4776 97.9765 14.9795 86.1921 10.2202C74.4078 5.46103 61.3865 4.70418 49.1301 8.06606C36.8738 11.4279 26.0609 18.7224 18.354 28.8281C10.647 38.9337 6.47266 51.2909 6.47266 64C6.47266 76.7091 10.647 89.0664 18.354 99.172C26.0609 109.278 36.8738 116.572 49.1301 119.934C61.3865 123.296 74.4078 122.539 86.1921 117.78C97.9765 113.021 107.871 104.522 114.356 93.592C114.585 93.4295 114.777 93.2191 114.917 92.9753C115.057 92.7315 115.143 92.4601 115.168 92.18ZM31.2597 94H40.4177C42.3351 101.547 45.8405 108.599 50.6997 114.684C42.1532 110.073 35.3322 102.816 31.2597 94ZM10.5497 66H20.5377C20.7201 74.2051 22.2916 82.32 25.1857 90H17.1857C13.1208 82.6317 10.8475 74.4099 10.5497 66ZM17.1897 38H25.1897C22.2956 45.68 20.7241 53.7949 20.5417 62H10.5497C10.8487 53.5898 13.1234 45.368 17.1897 38ZM97.7397 34H88.5817C86.6642 26.4526 83.1588 19.4011 78.2997 13.316C86.8461 17.9268 93.6671 25.1844 97.7397 34ZM118.45 62H108.462C108.279 53.7949 106.708 45.68 103.814 38H111.814C115.879 45.3684 118.152 53.5901 118.45 62ZM104.462 62H92.4757C92.3892 53.9207 91.4323 45.8743 89.6217 38H99.5437C102.612 45.6395 104.278 53.7695 104.462 62ZM62.4997 38V62H40.5237C40.6307 53.9104 41.6546 45.859 43.5757 38H62.4997ZM44.6797 34C48.6797 20.828 55.1837 11.646 62.4997 10.212V34H44.6797ZM62.4997 66V90H43.5757C41.6546 82.1411 40.6307 74.0896 40.5237 66H62.4997ZM62.4997 94V117.788C55.1837 116.354 48.6817 107.172 44.6797 94H62.4997ZM66.4997 90V66H88.4757C88.3686 74.0896 87.3447 82.1411 85.4237 90H66.4997ZM84.3197 94C80.3197 107.172 73.8137 116.354 66.4997 117.788V94H84.3197ZM66.4997 62V38H85.4237C87.3447 45.859 88.3686 53.9104 88.4757 62H66.4997ZM66.4997 34V10.212C73.8137 11.646 80.3157 20.828 84.3197 34H66.4997ZM50.6997 13.316C45.8405 19.4011 42.3351 26.4526 40.4177 34H31.2597C35.3322 25.1844 42.1532 17.9268 50.6997 13.316ZM39.3757 38C37.5657 45.8743 36.6095 53.9208 36.5237 62H24.5377C24.721 53.7696 26.3863 45.6397 29.4537 38H39.3757ZM24.5377 66H36.5237C36.6095 74.0792 37.5657 82.1257 39.3757 90H29.4537C26.3863 82.3604 24.721 74.2304 24.5377 66ZM78.2997 114.684C83.1588 108.599 86.6642 101.547 88.5817 94H97.7397C93.6671 102.816 86.8461 110.073 78.2997 114.684ZM89.6217 90C91.4323 82.1258 92.3892 74.0793 92.4757 66H104.462C104.278 74.2305 102.612 82.3605 99.5437 90H89.6217ZM108.462 66H118.45C118.151 74.4103 115.876 82.632 111.81 90H103.81C106.705 82.3203 108.278 74.2054 108.462 66ZM109.374 34H102.144C99.0848 27.1683 94.6608 21.0346 89.1437 15.976C97.2998 20.1807 104.259 26.3812 109.374 34ZM39.8537 15.976C34.3377 21.0352 29.9145 27.1689 26.8557 34H19.6257C24.7393 26.3813 31.6981 20.1808 39.8537 15.976ZM19.6257 94H26.8557C29.9151 100.831 34.339 106.965 39.8557 112.024C31.6993 107.82 24.7399 101.619 19.6257 94ZM89.1437 112.024C94.6608 106.965 99.0848 100.832 102.144 94H109.374C104.259 101.619 97.2998 107.819 89.1437 112.024Z" fill=currentColor /></svg></div></div>'

$svgTwitter = '<div class="partner-inner-icon"><div class="svg w-embed"><svg width="100%" height="100%" viewBox="0 0 128 128" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M25.8044 28.0703L55.4454 67.7032L25.6172 99.9265H32.3303L58.4449 71.7146L79.5448 99.9265H102.39L71.0811 58.0643L98.845 28.0703H92.1318L68.0816 54.053L48.6495 28.0703H25.8044ZM35.6765 33.0152H46.1716L92.5162 94.9808H82.0211L35.6765 33.0152Z" fill=currentColor /></svg></div></div>'

$svgDiscord = '<div class="partner-inner-icon"><div class="svg w-embed"><svg width="100%" height="100%" viewBox="0 0 129 128" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M110.298 31.4363C95.3972 20.2875 81.1227 20.5998 81.1227 20.5998L79.6635 22.2664C97.3774 27.5809 105.609 35.3953 105.609 35.3953C80.2663 21.4421 47.9847 21.5419 21.6244 35.3953C21.6244 35.3953 30.1684 27.1637 48.9243 21.8491L47.8823 20.5985C47.8823 20.5985 33.7114 20.2862 18.7073 31.435C18.7073 31.435 3.70312 58.4225 3.70312 91.6616C3.70312 91.6616 12.4558 106.666 35.4842 107.395C35.4842 107.395 39.3396 102.81 42.4654 98.8513C29.2314 94.8923 24.2305 86.6606 24.2305 86.6606C32.5441 91.8625 40.9511 95.1189 51.4266 97.1848C68.4711 100.693 89.6718 97.0862 105.505 86.6606C105.505 86.6606 100.296 95.1009 86.6459 98.9563C89.7716 102.812 93.5233 107.292 93.5233 107.292C116.549 106.563 125.302 91.5592 125.302 91.6629C125.302 58.4238 110.298 31.4363 110.298 31.4363ZM45.0689 81.9733C39.2334 81.9733 34.441 76.8673 34.441 70.5109C34.8673 55.2891 55.378 55.3365 55.698 70.5109C55.6967 76.8673 51.0081 81.9733 45.0689 81.9733ZM83.1015 81.9733C77.266 81.9733 72.4737 76.8673 72.4737 70.5109C72.9422 55.3185 93.1969 55.3121 93.7307 70.5109C93.7294 76.8673 89.0407 81.9733 83.1015 81.9733Z" fill=currentColor /></svg></div></div>'

# --- Link HTML builder ---
function Build-LinkHtml($link) {
    $iconSvg = switch ($link.type) {
        "twitter"  { $svgTwitter }
        "discord"  { $svgDiscord }
        default    { $svgGlobe }
    }
    
    $linkHtml = '<a href="' + $link.url + '" target="_blank" class="partner-link btn-arrow-parent w-inline-block">'
    $linkHtml += '<div class="hero-btn-frame w-embed"><svg width="100%" height="100%" viewBox="0 0 416 320" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M415.5 0.5V319.5H0.5V29.6777L24.2378 0.5H415.5Z" stroke="white"/></svg></div>'
    $linkHtml += '<div class="button-arrow show"><div class="svg w-embed"><svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M16.9148 16.9151L16.9148 22.2514L37.9771 22.2514L15.0292 45.1993L18.8004 48.9706L41.7484 26.0226V47.0849L47.0847 47.0849V16.9151H16.9148Z" fill=currentColor /></svg></div></div>'
    $linkHtml += $iconSvg
    $linkHtml += '<p>' + $link.label + '</p></a>'
    return $linkHtml
}

# --- Partner page builder ---
function Build-PartnerPage($partner, $template) {
    $name = $partner.name
    $slug = $partner.slug
    $icon = $partner.icon
    $addr = if ($partner.validator_address) { $partner.validator_address } else { "" }
    $explorer = if ($partner.explorer_url) { $partner.explorer_url } else { "" }

    $html = $template

    # 1. Replace data-wf-item-slug="lava"
    $html = $html.Replace('data-wf-item-slug="lava"', "data-wf-item-slug=""$slug""")

    # 2. Replace <title>
    $html = $html.Replace('<title>Lava | Staking with Breskulpeak</title>', "<title>$name | Staking with Breskulpeak</title>")

    # 3. Replace ALL meta descriptions (3 occurrences)
    $html = $html.Replace('Information about staking with our partner Lava', "Information about staking with our partner $name")

    # 4. Replace og:title and twitter:title (content before property)
    $html = $html.Replace('content="Lava | Staking with Breskulpeak"', "content=""$name | Staking with Breskulpeak""")

    # 5. Replace og:image and twitter:image paths
    $html = $html.Replace('content="../../assets/icons/lava.svg"', "content=""../../assets/icons/$icon""")

    # 6. Replace partner logo src
    $html = $html.Replace('src="../../assets/icons/lava.svg" loading="lazy" alt="Lava"', "src=""../../assets/icons/$icon"" loading=""lazy"" alt=""$name""")

    # 7. Replace h1
    $html = $html.Replace('<h1 class="h1-partner">Lava</h1>', "<h1 class=""h1-partner"">$name</h1>")

    # 8. Replace breadcrumb name (last one)
    $html = $html.Replace(
        '<div class="breadcrumbs-page"><p letters-fade-in-random="" text-split="">Lava</p></div>',
        "<div class=""breadcrumbs-page""><p letters-fade-in-random="""" text-split="""">$name</p></div>"
    )

    # 9. Replace validator address and explorer URL
    if ($addr -ne "") {
        # Replace the validator address text
        $html = $html.Replace(
            'fs-copyclip-element="copy-this" class="text-explorer">lava@valoper1szu3ehjnwrxdcr55xk53lj86l7kl4vshxz3wvq</p>',
            "fs-copyclip-element=""copy-this"" class=""text-explorer"">$addr</p>"
        )
        # Replace explorer href
        $html = $html.Replace(
            'href="https://explorer.stavr.tech/Lava-Testnet/staking/lava@valoper1szu3ehjnwrxdcr55xk53lj86l7kl4vshxz3wvq"',
            "href=""$explorer"""
        )
    } else {
        # Remove the entire explorer-wrap section if no address
        $explorerStart = '<div class="partner-explorer-wrap">'
        $explorerEnd = '</div></div>'
        $eIdx = $html.IndexOf($explorerStart)
        if ($eIdx -ge 0) {
            # Find the closing of the explorer section (icon-go link closing </a> then two </div>)
            $afterExplorer = $html.IndexOf('</a></div>', $eIdx)
            if ($afterExplorer -ge 0) {
                $cutEnd = $afterExplorer + '</a></div>'.Length
                $html = $html.Substring(0, $eIdx) + $html.Substring($cutEnd)
            }
        }
    }

    # 10. Replace partner links section
    $linksStart = '<div class="partner-links-wrap">'
    $linksEnd = '</div></div></div></section><section id="contact">'
    $lsIdx = $html.IndexOf($linksStart)
    $leIdx = $html.IndexOf($linksEnd)
    
    if ($lsIdx -ge 0 -and $leIdx -ge 0) {
        $before = $html.Substring(0, $lsIdx + $linksStart.Length)
        $after = $html.Substring($leIdx)
        
        # Build links HTML
        $linksHtml = ""
        foreach ($link in $partner.links) {
            if ($link.url -and $link.url -ne "#" -and $link.label -ne "") {
                $linksHtml += (Build-LinkHtml $link)
            }
        }
        
        $html = $before + $linksHtml + $after
    }

    return $html
}

# ============================================================
# BUILD ALL PARTNER PAGES
# ============================================================
Write-Host ""
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "    BreskulPeak Partner Builder v2" -ForegroundColor Cyan  
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host ""

$count = 0
$errors = 0

foreach ($partner in $data.partners) {
    $slug = $partner.slug
    $targetDir = Join-Path $root "partners\$slug"
    $targetFile = Join-Path $targetDir "index.html"

    # Create directory if needed
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        Write-Host "  NEW " -ForegroundColor Yellow -NoNewline
    } else {
        Write-Host "  OK  " -ForegroundColor Green -NoNewline
    }

    try {
        # Build the page
        $pageHtml = Build-PartnerPage $partner $templateRaw

        # Write file (UTF-8 without BOM)
        $utf8NoBom = New-Object System.Text.UTF8Encoding $false
        [System.IO.File]::WriteAllText($targetFile, $pageHtml, $utf8NoBom)
        
        $count++
        Write-Host "$($partner.name) -> partners/$slug/" -ForegroundColor White
    } catch {
        $errors++
        Write-Host "$($partner.name) -> FAILED: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "    Generated: $count pages" -ForegroundColor Green
if ($errors -gt 0) {
    Write-Host "    Errors: $errors" -ForegroundColor Red
}
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  HOW TO USE:" -ForegroundColor Yellow
Write-Host "  ----------------------------------------" -ForegroundColor DarkGray
Write-Host "  Add new partner:" -ForegroundColor White
Write-Host "    1. Edit partners.json - add new block" -ForegroundColor Gray
Write-Host "    2. Put icon in assets/icons/" -ForegroundColor Gray
Write-Host "    3. Run this script again" -ForegroundColor Gray
Write-Host ""
Write-Host "  Edit existing partner:" -ForegroundColor White
Write-Host "    1. Edit the entry in partners.json" -ForegroundColor Gray
Write-Host "    2. Run this script again" -ForegroundColor Gray
Write-Host ""
