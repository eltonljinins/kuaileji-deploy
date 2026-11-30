#!/bin/sh
# kuaileji-deploy — 在一台新的小 VPS 上部署 dun（现行快乐鸡同款方案）
#
# 做什么：
#   1. 检查 root 和系统类型，补齐 curl / bash 等前置依赖
#   2. 调用 dun 官方安装脚本（byJoey/dun），由它下载 dun + 官方 sing-box 并打开安装菜单
#   3. 打印装后核查清单
#
# 本脚本不包含、也不需要任何已有机器的凭据：
#   - 节点 UUID / Reality 密钥 / AnyTLS 填充方案都由 dun 在本机现场随机生成
#   - Cloudflare 凭据在 dun 安装过程中由你本人输入，只存本机 /etc/dun/cf.json（root 可读）
#
# 用法：
#   sh install.sh
# 可选环境变量：
#   DUN_INSTALL_URL  覆盖 dun 安装脚本地址（默认用官方 latest；快乐鸡当时装的是 dun 1.1.4）
set -eu

DUN_INSTALL_URL="${DUN_INSTALL_URL:-https://github.com/byJoey/dun/releases/latest/download/install.sh}"

if [ "$(id -u)" != "0" ]; then
  echo "请用 root 运行：su - 或 sudo -i 后再执行本脚本。" >&2
  exit 1
fi

# --- 前置依赖 -------------------------------------------------------------
if [ -f /etc/alpine-release ]; then
  # Alpine / OpenRC（NAT LXC 小鸡，如懒猫云 JP-Lite2）
  apk update
  apk add --no-cache bash curl ca-certificates openssl
elif command -v apt-get >/dev/null 2>&1; then
  apt-get update
  apt-get install -y curl ca-certificates
elif command -v dnf >/dev/null 2>&1; then
  dnf install -y curl ca-certificates
fi

command -v curl >/dev/null 2>&1 || { echo "curl 安装失败，终止。" >&2; exit 1; }
command -v bash >/dev/null 2>&1 || { echo "bash 安装失败，终止。" >&2; exit 1; }

echo "=== dun 官方安装脚本：$DUN_INSTALL_URL ==="
echo "接下来进入 dun 的交互安装。快乐鸡（NAT 机）的答法供参考："
echo "  - 选「三个一起装」（菜单 4）或装完后在服务器上直接跑：dun install all"
echo "  - NAT 机器选「映射端口」方式，外网端口逐项单独填、逐个回车，不要把几个端口粘成一行"
echo "    （快乐鸡当时填：Reality 20006、AnyTLS 20010、CF WS 20011；新机器按商家给你的映射表填）"
echo "  - Cloudflare 凭据：优先用限单个域名的 API Token（权限 Zone Read / DNS Edit /"
echo "    Origin Rules Edit / Config Rules Edit），上游默认的 Global API Key 也能用但权限过大"
echo "  - Hysteria2 可不装：NAT 机的 UDP 转发经常是坏的，快乐鸡就没装"
echo

# dun 官方一键命令等价做法：先下载再用 bash 执行
# （不用 bash <(curl ...) 进程替换，因为 Alpine 的 sh 不支持、且下载结果先落盘更可查）
curl -fsSL "$DUN_INSTALL_URL" -o /tmp/dun-install.sh
bash /tmp/dun-install.sh

cat <<'EOF'

=== 装后核查 ===
  dun             # 打开管理菜单，看各协议状态
  dun links       # 查看本机订阅和节点链接（只在本机看，不要外发存档）
  # NAT 机器再确认：面板里的端口映射与安装时填的外网端口一一对应
  # 重启验证（可选）：重启 VPS 后再跑一次 dun links，并用客户端实测一次出口 IP
=== 完成 ===
EOF
