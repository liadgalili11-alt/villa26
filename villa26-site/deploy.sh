#!/bin/bash
# וילה 26 - סקריפט פריסה ל-GitHub Pages
set -e

REPO_NAME="villa26"

cd "$(dirname "$0")"

echo "🌴 וילה 26 - פריסה ל-GitHub Pages"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# בדיקה ש-gh CLI מותקן ומאומת
if ! command -v gh &> /dev/null; then
  echo "❌ gh CLI לא מותקן. התקן מ: https://cli.github.com/"
  exit 1
fi
if ! gh auth status &> /dev/null; then
  echo "❌ gh CLI לא מאומת. הרץ: gh auth login"
  exit 1
fi

USER=$(gh api user --jq .login)
echo "👤 חשבון GitHub: $USER"
echo "📦 שם המאגר: $REPO_NAME"
echo ""

# git init אם צריך
if [ ! -d .git ]; then
  echo "📁 מאתחל git..."
  git init -b main
fi

# בדוק אם המאגר כבר קיים
if gh repo view "$USER/$REPO_NAME" &> /dev/null; then
  echo "ℹ️  המאגר $USER/$REPO_NAME כבר קיים. דוחף עדכון..."
  git add .
  git commit -m "Update site" || echo "(אין שינויים)"
  # ודא remote קיים
  if ! git remote get-url origin &> /dev/null; then
    git remote add origin "https://github.com/$USER/$REPO_NAME.git"
  fi
  git branch -M main
  git push -u origin main --force
else
  echo "🆕 יוצר מאגר חדש..."
  git add .
  git commit -m "Initial deploy: Villa 26 landing page"
  gh repo create "$REPO_NAME" --public --source=. --push
fi

echo ""
echo "🌐 מפעיל GitHub Pages..."
# הפעלת Pages - מ-branch main, מהשורש
gh api -X POST "repos/$USER/$REPO_NAME/pages" \
  -f "source[branch]=main" \
  -f "source[path]=/" 2>/dev/null || \
gh api -X PUT "repos/$USER/$REPO_NAME/pages" \
  -f "source[branch]=main" \
  -f "source[path]=/" 2>/dev/null || \
echo "(Pages כבר מופעל או יש לוודא ידנית)"

URL="https://$USER.github.io/$REPO_NAME/"

echo ""
echo "✅ הפריסה הושלמה!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🔗 כתובת האתר:"
echo "   $URL"
echo ""
echo "⏱️  הערה: עד דקה-דקתיים עד שהאתר יהיה זמין בפעם הראשונה."
echo ""
