# Mihomo

Mihomo 配置.

## 订阅

在 `config.yaml` 中填写订阅地址:

```yaml
proxy-providers:
  airport:
    url: "YOUR_SUB_URL"
```

Mihomo 同时支持完整的 Clash YAML 与 base64 节点列表.

## 策略组

`config.yaml` 定义三个策略组:

- `PROXY`: select 组, 也是规则的默认出口. 在 WebUI 中选择节点, 选择结果重启后保留.
- `AUTO`: 对 `airport` 提供者的全部节点做 url-test.
- `FALLBACK`: 对 `airport` 提供者的全部节点做 fallback.

规则默认指向 `PROXY`, 大多数场景只需切换 `PROXY` 中选中的节点.

## macOS

```bash
# 安装
brew install mihomo

# 配置
sudo mkdir -p /opt/homebrew/etc/mihomo/logs
cp config.yaml /opt/homebrew/etc/mihomo/config.yaml

# 测试配置
mihomo -t -d /opt/homebrew/etc/mihomo -f /opt/homebrew/etc/mihomo/config.yaml

# 注册服务
sudo cp one.metacubex.mihomo.plist /Library/LaunchDaemons/one.metacubex.mihomo.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/one.metacubex.mihomo.plist

# 卸载
sudo launchctl bootout system /Library/LaunchDaemons/one.metacubex.mihomo.plist
sudo rm /Library/LaunchDaemons/one.metacubex.mihomo.plist
```

### DNS

TUN 使用 fake-ip, 系统 DNS 必须首先指向 Mihomo:

```bash
networksetup -setdnsservers "Wi-Fi" 198.18.0.1 223.5.5.5
```

`198.18.0.1` 是 fake-ip 网关. `223.5.5.5` 在 Mihomo 停止运行时提供解析.

恢复 DHCP DNS:

```bash
networksetup -setdnsservers "Wi-Fi" Empty
```

## Linux

```bash
# 安装二进制
sudo cp mihomo /usr/local/bin/mihomo
sudo chmod +x /usr/local/bin/mihomo

# 配置
sudo mkdir -p /etc/mihomo
sudo cp config.yaml /etc/mihomo/config.yaml

# 注册服务
sudo cp mihomo.service /etc/systemd/system/mihomo.service
sudo systemctl daemon-reload
sudo systemctl enable --now mihomo

# 查看日志
journalctl -u mihomo -f
```

### DNS

TUN 使用 fake-ip, 系统 DNS 必须首先指向 Mihomo.

systemd-resolved:

```bash
sudo resolvectl dns <interface> 198.18.0.1 223.5.5.5
```

传统的 `/etc/resolv.conf`:

```text
nameserver 198.18.0.1
nameserver 223.5.5.5
```

`198.18.0.1` 是 fake-ip 网关. `223.5.5.5` 在 Mihomo 停止运行时提供解析.

部分发行版会覆盖 `/etc/resolv.conf`, 应使用发行版提供的持久化 DNS 配置方式.

## WebUI

```text
http://127.0.0.1:19581/ui/
```

### Catppuccin

用 Catppuccin Latte 替换 light 主题, 用 Catppuccin Mocha 替换 sunset 主题.

```css
[data-theme="light"],
[data-theme="light"][data-theme] {
  color-scheme: light;

  --color-base-100: #eff1f5;
  --color-base-200: #e6e9ef;
  --color-base-300: #dce0e8;
  --color-base-content: #4c4f69;

  --color-primary: #7287fd;
  --color-primary-content: #e6e9ef;
  --color-secondary: #ccd0da;
  --color-secondary-content: #4c4f69;
  --color-accent: #dc8a78;
  --color-accent-content: #e6e9ef;
  --color-neutral: #8c8fa1;
  --color-neutral-content: #e6e9ef;

  --color-info: #04a5e5;
  --color-info-content: #e6e9ef;
  --color-success: #40a02b;
  --color-success-content: #eff1f5;
  --color-warning: #df8e1d;
  --color-warning-content: #eff1f5;
  --color-error: #d20f39;
  --color-error-content: #eff1f5;
}

[data-theme="sunset"],
[data-theme="sunset"][data-theme] {
  color-scheme: dark;

  --color-base-100: #1e1e2e;
  --color-base-200: #181825;
  --color-base-300: #11111b;
  --color-base-content: #cdd6f4;

  --color-primary: #b4befe;
  --color-primary-content: #181825;
  --color-secondary: #313244;
  --color-secondary-content: #cdd6f4;
  --color-accent: #f5e0dc;
  --color-accent-content: #181825;
  --color-neutral: #7f849c;
  --color-neutral-content: #181825;

  --color-info: #89dceb;
  --color-info-content: #181825;
  --color-success: #a6e3a1;
  --color-success-content: #1e1e2e;
  --color-warning: #f9e2af;
  --color-warning-content: #1e1e2e;
  --color-error: #f38ba8;
  --color-error-content: #1e1e2e;
}

[data-theme] .bg-green-600 {
  background-color: var(--color-success);
}
[data-theme] .bg-yellow-500 {
  background-color: var(--color-warning);
}
[data-theme] .bg-red-500 {
  background-color: var(--color-error);
}
```

## API

```bash
curl http://127.0.0.1:19581/proxies
```
