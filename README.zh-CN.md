# Paleo 石器时代

本分支基于 [Paleo 意大利语数字版](https://github.com/Tannoiser2/Paleo)，同一个程序支持意大利语和简体中文。游戏由 Peter Rustemeyer 设计，Hans im Glück 出版，供个人非商业使用。

## 切换语言

在主菜单右上角的下拉框中选择「简体中文」或「Italiano」。第一次启动时按系统语言选择，未支持的语言使用意大利语。游戏把偏好保存在 `user://lingua.cfg`，与游戏进度分开。可在一种语言下存档，切换语言后继续，也可以与使用另一种语言的玩家联机。

中文内容包括界面、规则、行动、日志、联机提示和全部 222 张卡牌的名称。悬停在卡牌上可以查看放大图、简体牌文和补充说明。图片沿用原版，图上印刷的文字不会自动翻译。

## 可选的本地卡面

Windows 版支持按语言读取自己的 WebP 卡图。关闭游戏，将有权使用的图片按项目卡牌编号命名，放在以下目录，再启动游戏。

```text
%APPDATA%\Godot\app_userdata\Paleo\locales\zh_CN\carte\1.webp
```

可以只替换个别卡面，其余沿用原图。仓库不包含第三方中文卡图。图片不会随联机同步。

## 运行与验证

用 Godot 4.7 打开 `project.godot`，按 F5 运行。安装对应的导出模板后，可使用 Web 或 Windows Desktop 预设。命令行示例在项目根目录执行，最后一项字形检查需要 Python 和 fontTools。

```sh
godot --headless --path . --import
godot --headless --path . -s tests/i18n.gd
godot --headless --path . -s tests/zh.gd
godot --headless --path . -s tests/speciali.gd
godot --headless --path . -s tests/ripresa.gd
godot --headless --path . -s tests/sim.gd -- 56
python tools/controlla_glifi.py
```

## 维护翻译

- 在 `locales/index.json` 登记语言代码和显示名，参考 `locales/zh_CN.json` 创建同名语言文件。
- `messaggi` 按意大利语原文查找。翻译右侧的值，保留格式占位符的类型、顺序、换行和必要空格。
- `carte` 和 `spiegazioni` 分别按项目卡号提供牌名和补充说明。`regole` 是包含 BBCode 的规则文本。
- 暂未翻译的条目可以省略以使用意大利语。无需修改规则数据或重新编译卡牌。新文字系统可能需要额外字体。
- 中文字体为 [Noto Sans SC](assets/fonts/OFL-NotoSansSC.txt)，以 SIL OFL 1.1 授权。
