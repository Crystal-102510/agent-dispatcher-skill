#!/usr/bin/env bash
# 发布前隐私扫描 / Pre-publish privacy scan
# 用法 Usage: scripts/privacy-scan.sh [私人词表文件 private-terms-file]
#   私人词表：一行一个词（真名、公司名、项目名……），放在仓库外面，不要提交。
#   Private terms file: one term per line (real name, company, project...). Keep it OUTSIDE the repo.
# 退出码 Exit code: 0 = 干净 clean, 1 = 有命中 hits found
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SELF="scripts/privacy-scan.sh"
hits=0

scan() { # $1 = label, $2 = extended regex, $3 = extra grep flags
  local out
  out=$(cd "$ROOT" && grep -rnE $3 --exclude-dir=.git --exclude="$(basename "$SELF")" -e "$2" . 2>/dev/null)
  if [ -n "$out" ]; then
    echo "[命中 HIT] $1"; echo "$out" | sed 's/^/    /'; hits=1
  else
    echo "[通过 OK ] $1"
  fi
}

scan "本机路径 home paths"        '(/Users/|/home/)[A-Za-z0-9_.-]+' ""
scan "邮箱 emails"                '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' ""
scan "手机号 phone numbers"       '(^|[^0-9])1[3-9][0-9]{9}([^0-9]|$)' ""
scan "密钥 keys/tokens"           '(sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|xox[bap]-[A-Za-z0-9-]+|(api[_-]?key|secret|token|password)[\"'"'"' ]*[:=][\"'"'"' ]*[A-Za-z0-9_/+=-]{12,})' "-i"
# 写成 [x] 形式，避免脚本自己命中私人词表 / bracketed so the script doesn't match its own term list
scan "协作文档链接 doc-share links" '(f[e]ishu\.cn|l[a]rksuite\.com|l[a]rkoffice\.com|n[o]tion\.so|n[o]tion\.site)' "-i"
scan "IP 地址 IP addresses"       '([0-9]{1,3}\.){3}[0-9]{1,3}' ""

if [ "${1:-}" != "" ]; then
  if [ -f "$1" ]; then
    while IFS= read -r term || [ -n "$term" ]; do
      [ -z "$term" ] && continue
      case "$term" in \#*) continue;; esac
      out=$(cd "$ROOT" && grep -rniF --exclude-dir=.git -e "$term" . 2>/dev/null)
      if [ -n "$out" ]; then echo "[命中 HIT] 私人词 private term #$(printf '%s' "$term" | cksum | cut -c1-6)"; echo "$out" | sed 's/^/    /'; hits=1; fi
    done < "$1"
    echo "[完成 DONE] 私人词表已扫描 private terms scanned"
  else
    echo "找不到词表 terms file not found: $1"; exit 2
  fi
fi

[ $hits -eq 0 ] && echo "== 干净 CLEAN ==" || echo "== 有命中，发布前处理 HITS FOUND =="
exit $hits
