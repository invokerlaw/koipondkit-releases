#!/usr/bin/env bash
# 首次一键在 GitHub 创建私有源码仓 invokerlaw/KoiPondKit 与公开 CI 仓 invokerlaw/koipondkit-releases，
# 自动绑定只读 Deploy Key (KOIPONDKIT_SOURCE_KEY) 并推送触发首个 GitHub Actions 云端构建（本地零编译）
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PRIVATE_REPO="invokerlaw/KoiPondKit"
PUBLIC_CI_REPO="invokerlaw/koipondkit-releases"
SOURCE_DIR="/Users/lincoln/Develop/GitHub/AppStore/KoiPondKit"
CI_DIR="/Users/lincoln/Develop/GitHub/AppStore/koipondkit-releases"

echo "==> [1/4] Checking / Creating GitHub Repositories..."
gh auth switch -h github.com -u invokerlaw >/dev/null 2>&1 || true
if ! gh repo view "$PRIVATE_REPO" >/dev/null 2>&1; then
  gh repo create "$PRIVATE_REPO" --private --description "KoiPondKit — Shared 3D Song-Porcelain Koi Pond & Water Optics Engine for TypewriterKeyboard & PondHeist (Private Source)"
fi
if ! gh repo view "$PUBLIC_CI_REPO" >/dev/null 2>&1; then
  gh repo create "$PUBLIC_CI_REPO" --public --description "KoiPondKit — Public Cloud Source CI, 3D GPU Skinning & Water Optics Regression Gate & 4-Platform Verification"
fi

echo "==> [2/4] Provisioning Read-Only Deploy Key -> KOIPONDKIT_SOURCE_KEY..."
TMP_KEY="$(mktemp -u /tmp/koipondkit_ci_key.XXXXXX)"
ssh-keygen -t ed25519 -N "" -C "koipondkit-releases-ci-readonly" -f "$TMP_KEY" >/dev/null
EXISTING_IDS="$(gh api "repos/${PRIVATE_REPO}/keys" --jq '.[] | select(.title == "koipondkit-releases-ci-readonly") | .id' || true)"
for kid in $EXISTING_IDS; do
  gh api -X DELETE "repos/${PRIVATE_REPO}/keys/${kid}" >/dev/null || true
done
gh repo deploy-key add "${TMP_KEY}.pub" --repo "$PRIVATE_REPO" --title "koipondkit-releases-ci-readonly"
gh secret set KOIPONDKIT_SOURCE_KEY --repo "$PUBLIC_CI_REPO" < "$TMP_KEY"
rm -f "$TMP_KEY" "${TMP_KEY}.pub"

echo "==> [3/4] Pushing Private Source Repo (${PRIVATE_REPO})..."
git -C "$SOURCE_DIR" push -u origin main --force

echo "==> [4/4] Updating source-target.json & Pushing Public CI Repo (${PUBLIC_CI_REPO})..."
SHA="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
cat > "${CI_DIR}/source-target.json" <<EOF
{
  "repository": "${PRIVATE_REPO}",
  "branch": "main",
  "source_sha": "${SHA}",
  "note": "KoiPondKit v1.1: 5 Saltline/Tidewright 3D GPU & optical optimizations",
  "updated_at": "${NOW_UTC}"
}
EOF
git -C "$CI_DIR" add -A
git -C "$CI_DIR" commit -m "ci: target KoiPondKit@${SHA:0:7} for cloud macOS 15 build & test" || true
git -C "$CI_DIR" push -u origin main --force

echo "[ok] Done! Cloud CI runs:"
sleep 3
gh run list --repo "$PUBLIC_CI_REPO" --limit 3
