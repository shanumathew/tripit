# GitHub Actions & Netlify Deployment Setup

## Overview

This guide explains how to set up continuous deployment (CI/CD) for TripIT using GitHub Actions and Netlify.

## What Gets Automated

### On Every Push to `develop`:
- ✅ Run Flutter tests
- ✅ Analyze code
- ✅ Check formatting
- ✅ Build web version
- ✅ Save artifacts for 5 days

### On Every Push to `main`:
- ✅ Run all checks above
- ✅ Build optimized web release
- ✅ Deploy to Netlify automatically
- ✅ Create live URL

## Step-by-Step Setup

### 1. Create Netlify Account

1. Go to [netlify.com](https://netlify.com)
2. Sign up (or sign in)
3. Verify your email

### 2. Connect GitHub Repository

1. After login, go to **Team Overview**
2. Click **Add new site** → **Import an existing project**
3. Select **GitHub** as git provider
4. Authorize Netlify
5. Find and select `tripit` repository
6. Click **Deploy**

### 3. Get Your Site ID

1. After first deploy, go to **Site settings**
2. Scroll to **API ID** section
3. Copy the Site ID (looks like: `abc123def456`)
4. Save it (you'll need it next)

### 4. Create Netlify Personal Access Token

1. Go to **User Settings** (top right)
2. Click **Applications**
3. Click **New access token**
4. Give it a name: `GitHub Actions`
5. Copy the token (long string)
6. Save it securely (can't see it again!)

### 5. Add GitHub Secrets

These allow GitHub Actions to deploy to Netlify.

**In your GitHub repository:**

1. Go to **Settings** tab
2. Click **Secrets and variables** → **Actions**
3. Click **New repository secret**

**Add two secrets:**

#### Secret 1: NETLIFY_AUTH_TOKEN
- Name: `NETLIFY_AUTH_TOKEN`
- Value: (paste the token you copied)

#### Secret 2: NETLIFY_SITE_ID
- Name: `NETLIFY_SITE_ID`
- Value: (paste your Site ID)

### 6. Verify Setup

1. Check `.github/workflows/flutter_build.yml` exists
2. Check `netlify.toml` exists in root
3. Both files should be in the repository

## Your First Deployment

### Deploy to Production

```bash
# Make sure everything is committed
git add .
git commit -m "Deploy to production"

# Push to main branch (triggers deployment)
git push origin main
```

### What Happens:

1. GitHub Actions starts automatically
2. Runs tests and builds
3. Deploys to Netlify
4. Visit your site at: `https://<your-site-id>.netlify.app`

### Check Deployment Status

**In GitHub:**
1. Go to **Actions** tab
2. See workflow runs
3. Click a run to see details
4. Look for green checkmarks ✅

**In Netlify:**
1. Go to your site
2. Click **Deploys** tab
3. See deployment history
4. Check build logs if needed

## Workflow Details

### File: `.github/workflows/flutter_build.yml`

Triggers on:
- Push to `main` or `develop`
- Pull requests to `main` or `develop`

**Jobs:**

#### Build Job (runs always)
```
1. Checkout code
2. Setup Flutter
3. Get dependencies
4. Run code generation
5. Analyze code
6. Check formatting
7. Run tests
8. Build web
9. Upload artifacts
```

#### Deploy Job (runs only on main)
```
1. Build web (release version)
2. Deploy to Netlify
3. Create/update live URL
```

### File: `netlify.toml`

Configuration for Netlify:
```
- Build command: flutter build web --release
- Publish directory: build/web
- Redirect: All routes to index.html (for SPA)
```

## Common Tasks

### Redeploy Latest

```bash
git commit --allow-empty -m "Trigger redeploy"
git push origin main
```

### Check Build Logs

1. **GitHub Actions:**
   - Actions tab → Latest run → Click job name
   - See all build output

2. **Netlify:**
   - Deploys tab → Click deploy → See logs

### Disable Auto Deploy

Edit `.github/workflows/flutter_build.yml`:
- Change `if: github.ref == 'refs/heads/main'` to `if: false`

### Manual Deploy

1. Build locally:
   ```bash
   flutter build web --release
   ```

2. Deploy to Netlify:
   ```bash
   npm install -g netlify-cli
   netlify login
   netlify deploy --prod --dir=build/web
   ```

## Troubleshooting

### Deploy Failed - Build Error

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
git add .
git commit -m "Fix build"
git push origin main
```

### Deploy Failed - Tests Failed

**Solution:**
1. Run locally: `flutter test`
2. Fix failing tests
3. Push again

### Netlify Secrets Not Working

**Solution:**
1. Verify secret names exactly match:
   - `NETLIFY_AUTH_TOKEN` (not token)
   - `NETLIFY_SITE_ID` (not site_id)
2. Delete and recreate secrets
3. Redeploy

### Site Not Found at netlify.app

**Solution:**
1. Verify Site ID in secrets
2. Check Netlify Dashboard that site exists
3. Wait 5 minutes for DNS propagation

### Flutter Build Takes Too Long

**Solution:**
- This is normal (first build ~5 min)
- Subsequent builds are faster (~2 min)
- GitHub Actions has free 2000 minutes/month

## Security Best Practices

1. ✅ Never commit secrets (use GitHub Secrets)
2. ✅ Rotate tokens regularly
3. ✅ Use branch protection (require reviews before merge to main)
4. ✅ Monitor Actions logs for unauthorized access
5. ✅ Use separate tokens for different services

## Advanced Setup

### Custom Domain

1. In Netlify, go to **Domain settings**
2. Add your custom domain
3. Follow DNS setup instructions
4. Update GitHub Actions URL in README

### Staging Environment

Use `develop` branch for staging:

```bash
# Create develop branch if not exists
git checkout -b develop

# Push to develop (auto deploys to netlify dev/preview)
git push origin develop
```

### Environment Variables

For secrets needed in app (API keys, etc.):

1. Add to GitHub Secrets (with `REACT_APP_` prefix for web)
2. Reference in workflow: `env: { SECRET_KEY: ${{ secrets.SECRET_KEY }} }`
3. Access in Flutter code

### Pull Request Previews

Netlify auto-creates preview URLs for PRs:
1. Create PR to `main`
2. GitHub Actions runs checks
3. Netlify creates preview deploy
4. Link appears in PR comments
5. Reviewers can test changes

## Monitoring

### Set Up Notifications

**GitHub:**
1. Settings → Notifications
2. Watch repository for Actions updates

**Netlify:**
1. Site settings → Build & deploy → Notifications
2. Add Slack/Email notifications
3. Get alerts on deploy success/failure

## Rollback

If something breaks in production:

```bash
# Revert to previous commit
git revert <commit-hash>
git push origin main

# Or switch back to working version
git reset --hard <working-commit-hash>
git push origin main --force
```

Netlify automatically redeployed with previous working version.

## Cost Breakdown

- **GitHub Actions**: Free (2000 min/month)
- **Netlify**: Free tier (100 GB bandwidth/month)
- **Total**: $0/month for basic usage

Paid tiers available if needed for more resources.

## Testing Deployment Locally

Before pushing, test build locally:

```bash
# Web build
flutter build web --release
cd build/web
python -m http.server 8000
# Visit http://localhost:8000
```

## Performance Tips

1. **Optimize bundle size:**
   - Use `--split-per-abi` for Android
   - Enable dart2js optimizations

2. **Reduce build time:**
   - Cache dependencies (already done in workflow)
   - Use `--fast-start` for web

3. **Monitor:** Use GitHub Actions dashboard

## Next Steps

1. ✅ Follow all setup steps above
2. ✅ Verify secrets are created
3. ✅ Push to `main` branch
4. ✅ Check Actions tab for success
5. ✅ Visit your live site on Netlify!
6. ✅ Share the URL with team!

## Support

### Common Issues

See `flutter_build.yml` comments for detailed workflow.

### Help Resources

- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Netlify Docs](https://docs.netlify.com)
- [Flutter Web Docs](https://flutter.dev/web)

---

**Your app is now production-ready with zero-downtime deployments!** 🚀
