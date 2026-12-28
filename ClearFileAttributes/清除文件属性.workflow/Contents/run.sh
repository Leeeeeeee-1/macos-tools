#!/bin/zsh
ok=0
fail=0
skip=0
sample_removed=""
failed_list=""

for f in "$@"; do
  [ -e "$f" ] || continue

  # 系统关键路径保护
  case "$f" in
    /|/System|/usr|/bin|/sbin|/private|/Applications)
      skip=$((skip + 1))
      continue
      ;;
  esac

  # 记录清理前的扩展属性名称（最多取几个做展示）
  if [ -z "$sample_removed" ]; then
    before=$(/usr/bin/xattr "$f" 2>/dev/null | head -n 4 | tr '\n' ' ')
  fi

  # 先解除文件锁定（uchg），否则锁定状态下无法清除扩展属性
  /usr/bin/chflags -R nouchg "$f" 2>/dev/null

  # 递归清除所有扩展属性，不改动权限位和 ACL
  err=$(/usr/bin/xattr -cr "$f" 2>&1)
  rc=$?

  # 校验是否还有残留
  if [ $rc -ne 0 ]; then
    fail=$((fail + 1))
    first_err=$(printf '%s' "$err" | head -n 1)
    if [ ${#failed_list} -lt 800 ]; then
      failed_list="${failed_list}• $(basename "$f"): ${first_err}"$'\n'
    fi
  else
    ok=$((ok + 1))
    [ -n "$before" ] && [ -z "$sample_removed" ] && sample_removed="$before"
  fi
done

msg="已处理 ${ok} 个项目"
if [ -n "$sample_removed" ]; then
  msg="${msg}，已清除如 ${sample_removed}等扩展属性"
fi
if [ $skip -gt 0 ]; then
  msg="${msg}；跳过 ${skip} 个受保护的系统路径"
fi

if [ $fail -gt 0 ]; then
  /usr/bin/osascript -e "display dialog \"部分项目未能完全清除（共 ${fail} 项失败，多为系统 SIP 保护）：\n\n${failed_list}\" with title \"清除文件属性\" buttons {\"知道了\"} default button \"知道了\" with icon caution" >/dev/null 2>&1
else
  /usr/bin/osascript -e "display notification \"${msg}\" with title \"清除文件属性\"" >/dev/null 2>&1
fi
