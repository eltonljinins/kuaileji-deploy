# kuaileji-deploy

在一台新的小 VPS 上，复刻「快乐鸡」（懒猫云日本 NAT 小鸡）的现行节点部署：
[dun](https://github.com/byJoey/dun)（byJoey）管理 + 官方 sing-box，
Reality 偷自己 + AnyTLS（+ 可选 CF WS），自带订阅。

> 本仓库只含部署脚本和说明，**不含任何已有机器的节点链接、UUID、密钥或订阅地址**。
> 每台新机器的凭据都由 dun 在安装时现场随机生成，只留在那台机器上。

## 一键部署

在新 VPS 上以 root 登录后：

```sh
# Alpine 小鸡先补 git（Debian/Ubuntu 把 apk 换成 apt-get install -y git）
apk add --no-cache git

git clone https://github.com/eltonljinins/kuaileji-deploy.git
cd kuaileji-deploy
sh install.sh
```

也可以跳过 clone，直接跑上游官方一键命令（本仓库的 `install.sh` 本质上就是给它加了前置检查和快乐鸡的实测答法提示）：

```sh
bash <(curl -fsSL https://github.com/byJoey/dun/releases/latest/download/install.sh)
```

## 前提

- 一台 VPS，root 登录。普通 VPS 用 Debian / Ubuntu 等 systemd 系统即可；
  NAT LXC 小鸡（如懒猫云）是 Alpine / OpenRC，dun 同样支持，安装时选「映射端口」方式。
- 一个已接入 Cloudflare 的域名。
- Cloudflare 凭据（二选一）：
  - **推荐**：限单个域名的 API Token，权限 `Zone Read` / `DNS Edit` / `Origin Rules Edit` / `Config Rules Edit`（快乐鸡用的就是这种，Token 名 `dun-jp`）；
  - 或上游默认的 Global API Key（权限覆盖整个 CF 账号，能不用就不用）。
- NAT 机器：先在商家面板把端口映射开好，再记下每个外网端口对应的内网端口。

## 安装时怎么答（快乐鸡实测口径）

1. 菜单选「三个一起装」，或装完后在服务器上跑 `dun install all`。
2. **NAT 机器的外网端口逐项单独填、逐个回车。** 把几个端口粘成一行会被安装器跳过，
   生成的链接会是内网端口、外网连不上——快乐鸡第一次就栽在这，重装才对。
   快乐鸡当时的填法（新机器按自己的映射表换）：Reality `20006`、AnyTLS `20010`、CF WS `20011`。
3. Hysteria2 可以不装：NAT 机的 UDP 转发经常是坏的（快乐鸡抓包证实 QUIC 握手完不成），装了也用不了。
4. 装完只留速度好的协议即可，不需要的用 `dun remove <协议>` 卸掉，订阅会自动跟着变。

## 装后管理

```sh
dun            # 管理菜单
dun links      # 本机订阅和节点链接（只在本机看，不要截图外发、不要存进任何仓库）
dun log        # 看日志
dun rehost     # 换节点域名
dun upgrade    # 更新 dun
dun uninstall  # 全部卸载（注意：会连 dun 本体一起删，重装要重新下载）
```

订阅形式（地址以 `dun links` 在本机打印的为准）：

- `https://<节点域名>:<Reality外网端口>/<随机路径>/sub` — v2rayN / Shadowrocket / NekoBox
- `https://<节点域名>:<Reality外网端口>/<随机路径>/clash` — Clash Verge / FlClash / mihomo

## 版本记录

- 快乐鸡现行：dun 1.1.4 + sing-box 1.14.5（2026-11-27 装）。
- 本仓库默认跟随上游 latest；要固定版本时给 `install.sh` 传 `DUN_INSTALL_URL` 环境变量指向对应 release 的 `install.sh`。

## 安全约定

- 不要把任何机器的 `nodes.txt`、`/etc/dun/`、`/etc/sing-box/`、带密钥的 config JSON 提交到本仓库（`.gitignore` 已排除这些文件名，但提交前仍请自查一遍）。
- Cloudflare 凭据只存服务器本机 `/etc/dun/cf.json`（root 可读），不进仓库、不进聊天记录。
