# config.d

Linux 与 macOS 的个人配置文件.

以下命令均在本目录执行. 在其他目录执行时, 请将 `$PWD` 替换为仓库的实际路径.

## bash

Linux 的 Bash 配置.

```bash
ln -sf "$PWD/bash/bashrc" "$HOME/.bashrc"
ln -sf "$PWD/bash/profile" "$HOME/.profile"
mkdir -p "$HOME/.local/share/bash"
ln -sf "$PWD/bash/completions" "$HOME/.local/share/bash/completions"
```

## zsh

Zsh 配置, 目前在 macOS 上使用.

```bash
ln -sf "$PWD/zsh/zshenv" "$HOME/.zshenv"
mkdir -p "$HOME/.config/zsh"
ln -sf "$PWD/zsh/zshrc" "$HOME/.config/zsh/.zshrc"
ln -sf "$PWD/zsh/zfunc" "$HOME/.config/zsh/zfunc"
```

## helix

Helix 编辑器配置与配色.

```bash
ln -sf "$PWD/helix" "$HOME/.config/helix"
```

## pip

Python 的 pip 与 REPL 历史记录配置.

```bash
ln -sf "$PWD/pip" "$HOME/.config/pip"
```

## rime

Rime 输入法配置.

```bash
"$PWD/rime/install-cli.sh"
"$PWD/rime/install.sh" macos
"$PWD/rime/package.sh"
```

完整安装步骤见 `rime/README.md`.

## others

其他配置.

### mihomo

Mihomo 配置, LaunchDaemon plist 与 systemd 服务单元.
安装说明见 [`others/mihomo/README.md`](others/mihomo/README.md).

### git

Git 用户配置. 使用前复制并替换占位符.

```bash
mkdir -p "$HOME/.config/git"
cp "$PWD/others/git.conf" "$HOME/.config/git/config"
nano "$HOME/.config/git/config"
```

### ssh

SSH 客户端配置.

```bash
mkdir -p "$HOME/.ssh"
ln -sf "$PWD/others/ssh.conf" "$HOME/.ssh/config"
```

### npm

npm 用户配置.

```bash
ln -sf "$PWD/others/npmrc" "$HOME/.config/npmrc"
```

### paru

Paru 配置.

```bash
ln -sf "$PWD/others/paru.conf" "$HOME/.config/paru.conf"
```

### fastfetch

fastfetch 显示配置.

```bash
ln -sf "$PWD/others/fastfetch" "$HOME/.config/fastfetch"
```

### fontconfig

fontconfig 字体替换规则. 全局安装需要 `sudo`.

```bash
mkdir -p "$HOME/.config/fontconfig"
cp "$PWD/others/local.conf" "$HOME/.config/fontconfig/fonts.conf"
sudo cp "$PWD/others/local.conf" "/etc/fonts/local.conf"
```

### NetworkManager 与 systemd-resolved

NetworkManager 将 DNS 交给 `systemd-resolved`.

```bash
sudo ln -sf "$PWD/others/nm.conf" "/etc/NetworkManager/conf.d/nm.conf"
```

在 `/etc/systemd/resolved.conf` 中设置上游 DNS:

```ini
[Resolve]
DNS=198.18.0.1
FallbackDNS=223.5.5.5
```

`198.18.0.1` 是 Mihomo 的 fake-ip DNS, 必须放在首位. `223.5.5.5` 在 Mihomo 停止运行时提供备用解析.

重启相关服务:

```bash
sudo systemctl restart systemd-resolved
sudo systemctl restart NetworkManager
sudo systemctl restart mihomo
```

### tlp

TLP 电池充电阈值配置.

```bash
sudo ln -sf "$PWD/others/tlp-bat.conf" "/etc/tlp.d/10-tlp-bat.conf"
```

### irbrc

Ruby IRB 历史记录配置.

```bash
ln -sf "$PWD/others/irbrc" "$HOME/.config/irbrc"
```

### unused.conf

备用环境变量, 默认不安装.
