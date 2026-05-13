Write-Host "🚀 正在部署到 Cloudflare Pages..." -ForegroundColor Cyan
wrangler pages deploy . --project-name rain
Write-Host "✅ 部署完成！" -ForegroundColor Green
