#!/usr/bin/env bash
# Публикация «Тревога · Самара» на GitHub Pages
set -euo pipefail

TOKEN="${GH_TOKEN:-}"
REPO="${GH_REPO:-samara-alert-map}"
BRANCH="main"

if [[ -z "$TOKEN" ]]; then
  echo "❌ Токен не задан. Экспортируй: export GH_TOKEN=ghp_..."
  exit 1
fi

cd "$(dirname "$0")"

echo "▶ Переименовываю ветку в $BRANCH..."
git branch -M "$BRANCH" 2>/dev/null || true

echo "▶ Определяю владельца аккаунта..."
OWNER=$(curl -s -H "Authorization: token $TOKEN" https://api.github.com/user | python3 -c "import sys,json;print(json.load(sys.stdin).get('login',''))" 2>/dev/null)
if [[ -z "$OWNER" ]]; then
  echo "❌ Не удалось определить владельца. Проверь токен."
  exit 1
fi
echo "   Владелец: $OWNER"

echo "▶ Создаю репозиторий $OWNER/$REPO (если нет)..."
CREATE_RESP=$(curl -s -X POST -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO\",\"private\":false,\"homepage\":\"https://$OWNER.github.io/$REPO/\"}")
echo "$CREATE_RESP" | python3 -c "import sys,json;d=json.load(sys.stdin);print('   OK' if d.get('full_name') else '   уведомление/уже существует')" 2>/dev/null || true

echo "▶ Добавляю remote (без сохранения токена)..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$OWNER/$REPO.git"

echo "▶ Отправляю ветку $BRANCH (с токеном)..."
git push "https://$OWNER:$TOKEN@github.com/$OWNER/$REPO.git" "$BRANCH" 2>&1 | grep -v "ghp_" || true

echo "▶ Включаю GitHub Pages (ветка $BRANCH, корень)..."
curl -s -X POST -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$OWNER/$REPO/pages" \
  -d "{\"source\":{\"branch\":\"$BRANCH\",\"path\":\"/\"}}" \
  | python3 -c "import sys,json;d=json.load(sys.stdin);print('   Pages включены' if d.get('html_url') else ('   ответ: '+str(d)))" 2>/dev/null

echo ""
echo "======================================================"
echo " ✅ Готово!"
echo "    Адрес сайта: https://$OWNER.github.io/$REPO/"
echo "    (первое открытие — через 1–3 минуты)"
echo "======================================================"
