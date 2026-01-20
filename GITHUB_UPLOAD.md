# GitHub Upload Guide for HUSH

## What Has Been Done

Git repository has been initialized locally with:
- All source files committed
- Proper .gitignore configured
- Initial commit with v1.0.0 message

## Next Steps: Push to GitHub

### Option 1: Create New Repository on GitHub (Recommended)

#### Step 1: Create Repository on GitHub

1. Go to https://github.com
2. Click the "+" icon in top right
3. Select "New repository"
4. Configure repository:
   - **Name**: `hush` or `hush-anonymous-chat`
   - **Description**: "HUSH - Anonymous real-time chat application built with Flutter and Node.js"
   - **Visibility**: Choose Public or Private
   - **DO NOT** initialize with README, .gitignore, or license (we already have these)

5. Click "Create repository"

#### Step 2: Connect Local Repository to GitHub

GitHub will show you commands. Use these in your terminal:

```powershell
cd C:\flutter_project\hush

# Add GitHub as remote origin (replace YOUR_USERNAME and REPO_NAME)
git remote add origin https://github.com/YOUR_USERNAME/REPO_NAME.git

# Rename default branch to main (if not already)
git branch -M main

# Push to GitHub
git push -u origin main
```

**Example** (replace with your actual username):
```powershell
git remote add origin https://github.com/yourusername/hush.git
git branch -M main
git push -u origin main
```

#### Step 3: Verify Upload

1. Refresh your GitHub repository page
2. Verify all files are visible
3. Check that README.md displays correctly

### Option 2: Using GitHub Desktop (Easier for Beginners)

1. Download and install GitHub Desktop (https://desktop.github.com)
2. Open GitHub Desktop
3. Click "Add" > "Add Existing Repository"
4. Browse to: `C:\flutter_project\hush`
5. Click "Add Repository"
6. Click "Publish repository" button
7. Choose repository name and visibility
8. Click "Publish repository"

### Option 3: Using GitHub CLI

```powershell
# Install GitHub CLI first: winget install GitHub.cli

cd C:\flutter_project\hush

# Login to GitHub
gh auth login

# Create repository and push
gh repo create hush --public --source=. --remote=origin --push
```

## What Gets Uploaded

### Included Files
- All Flutter source code (`lib/` directory)
- Backend source code (`backend/` directory)
- Android configuration
- Documentation (README.md, DEPLOYMENT.md, etc.)
- Build scripts
- Configuration files

### Excluded Files (via .gitignore)
- `node_modules/` (backend dependencies)
- `.env` files (environment secrets)
- Build artifacts (`*.apk`, `*.aab`)
- Signing keys (`*.jks`, `*.keystore`)
- IDE files (`.vscode/`, `.idea/`)
- Flutter build cache (`.dart_tool/`, `build/`)

## After Upload

### Update Repository Settings

1. Go to repository settings on GitHub
2. Add repository description
3. Add topics/tags:
   - `flutter`
   - `dart`
   - `nodejs`
   - `socketio`
   - `chat-application`
   - `anonymous-chat`
   - `real-time`

4. Set up branch protection (optional but recommended):
   - Require pull request reviews
   - Require status checks

### Add a LICENSE

If making the repository public, consider adding a license:

1. Click "Add file" > "Create new file"
2. Name it `LICENSE`
3. GitHub offers template chooser
4. Common choices:
   - MIT License (permissive)
   - Apache License 2.0 (permissive with patent protection)
   - GPL v3 (copyleft)

### Update README Badges (Optional)

Add status badges to README.md:

```markdown
![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Node.js](https://img.shields.io/badge/Node.js-16%2B-green)
![Android](https://img.shields.io/badge/Android-5.0%2B-brightgreen)
```

## Deploying Backend to Render from GitHub

Once code is on GitHub, follow DEPLOYMENT.md:

1. Connect GitHub to Render
2. Select your repository
3. Configure service with `backend/` as root directory
4. Deploy

Render will automatically:
- Detect Node.js
- Run `npm install`
- Start your server
- Provide public HTTPS URL

## Repository Maintenance

### Making Changes

```powershell
cd C:\flutter_project\hush

# Make your code changes
# ...

# Check what changed
git status

# Stage changes
git add .

# Commit with descriptive message
git commit -m "Add feature: describe what you added"

# Push to GitHub
git push
```

### Viewing Commit History

```powershell
git log --oneline --graph --all
```

### Creating Releases

When ready to create v1.1, v1.2, etc:

```powershell
git tag -a v1.0.0 -m "Release v1.0.0 - Initial production release"
git push origin v1.0.0
```

On GitHub:
1. Go to "Releases"
2. Click "Draft a new release"
3. Select tag (v1.0.0)
4. Add release notes
5. Attach APK/AAB files
6. Publish release

## Common Git Commands

```powershell
# View status
git status

# View changes
git diff

# View remote URL
git remote -v

# Pull latest changes
git pull

# Create new branch
git checkout -b feature-name

# Switch branches
git checkout main

# Merge branch
git merge feature-name

# View all branches
git branch -a
```

## Troubleshooting

### Authentication Issues

If push fails with authentication error:

**Use Personal Access Token**:
1. Go to GitHub Settings > Developer settings > Personal access tokens
2. Generate new token (classic)
3. Select scopes: `repo` (full control)
4. Copy token
5. Use as password when pushing:
   ```powershell
   git push
   # Username: your_github_username
   # Password: paste_token_here
   ```

**Or use SSH**:
1. Generate SSH key: `ssh-keygen -t ed25519 -C "your_email@example.com"`
2. Add to GitHub: Settings > SSH and GPG keys > New SSH key
3. Change remote to SSH:
   ```powershell
   git remote set-url origin git@github.com:USERNAME/REPO.git
   ```

### Large File Issues

If push fails due to file size:
- Check what large files exist: `git ls-files --others --ignored --exclude-standard`
- Ensure .gitignore excludes build artifacts
- APK files should NOT be in Git (use Releases instead)

### Undo Last Commit (Not Pushed)

```powershell
git reset --soft HEAD~1  # Keeps changes staged
git reset HEAD~1         # Keeps changes unstaged
git reset --hard HEAD~1  # Discards changes (careful!)
```

## Security Checklist

Before pushing to public repository:

- [ ] No API keys in code
- [ ] No passwords in code
- [ ] `.env` files in .gitignore
- [ ] `android/key.properties` in .gitignore
- [ ] Keystore files (`.jks`) in .gitignore
- [ ] No database credentials
- [ ] No hardcoded tokens

All sensitive values should be environment variables, documented in `.env.example` but not committed.

## Quick Reference

**Initialize Git**: `git init`
**Check status**: `git status`
**Stage all files**: `git add .`
**Commit**: `git commit -m "message"`
**Add remote**: `git remote add origin URL`
**Push**: `git push -u origin main`
**Pull**: `git pull`
**View remotes**: `git remote -v`

## Summary

Your HUSH project is ready to be pushed to GitHub. After uploading:

1. Code will be version controlled
2. Render can deploy directly from GitHub
3. Collaborators can contribute
4. Issues and pull requests enabled
5. Automatic backups

Follow the steps above to complete the upload, then update DEPLOYMENT.md with your actual GitHub repository URL.
