# SJTU PPT Kit

基于 [SJTUBeamer](https://github.com/sjtug/SJTUBeamer) 的 Codex + LaTeX 工具包，用于把项目里的结果图、实验记录和阶段进展整理成上海交通大学风格的 Beamer 幻灯片。

## 功能

- 生成高质量学术幻灯片（PDF），支持中文和数学公式
- 3 套预设模板：学术报告、毕业答辩、组会汇报
- 支持把本项目安装成 Codex skill
- 支持在别的新项目目录中直接创建独立 PPT 工程
- PDF → PPTX 转换（WPS 优先，PyMuPDF 图片模式兜底）

## 环境配置

1. **MiKTeX**（含 XeLaTeX）：
   ```powershell
   winget install MiKTeX.MiKTeX
   ```

2. **Perl**（latexmk 依赖）：
   ```powershell
   winget install StrawberryPerl.StrawberryPerl
   ```

3. **Python 依赖**（PPTX 转换）：
   ```powershell
   pip install PyMuPDF python-pptx Pillow
   ```

4. **安装到 Codex**：
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\install_codex_skill.ps1
   ```

## 如何使用

### 在 Codex 里直接使用

安装后，可以在 Codex 中直接说：

```text
Use $sjtu-ppt-kit to create a weekly group meeting deck from my project results.
```

也可以直接中文描述，例如：

- “用 `$sjtu-ppt-kit` 帮我做一个组会汇报”
- “用 `$sjtu-ppt-kit` 根据这个项目的 results 目录生成 PPT”
- “用 `$sjtu-ppt-kit` 帮我把这周进展整理成组会汇报”

### 在别的新项目里使用

假设你的新项目在 `D:\MyProject`，已经有很多结果图：

```powershell
powershell -ExecutionPolicy Bypass -File "D:\1.SJTU Group\PPT_Test\sjtu-beamer-ppt-main\sjtu-ppt-kit\scripts\new_ppt_project.ps1" `
  -TargetDir "D:\MyProject\ppt" `
  -Template "group-meeting" `
  -TexName "weekly-report.tex"
```

然后：

1. 把要汇报的图放到 `D:\MyProject\ppt\results\` 或 `figures\`
2. 让 Codex 帮你改 `weekly-report.tex`
3. 在 `D:\MyProject\ppt` 里编译：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\compile_tex.ps1 -TexFile weekly-report.tex
```

4. 如果需要 PPTX：

```powershell
python .\scripts\pdf_to_pptx.py --input weekly-report.pdf
```

## 模板

| 模板 | 文件 | 适用场景 |
|------|------|----------|
| 学术报告 | `templates/academic-report.tex` | 课程汇报、文献汇报、正式学术报告 |
| 毕业答辩 | `templates/thesis-defense.tex` | 本科/硕士/博士答辩 |
| 组会汇报 | `templates/group-meeting.tex` | 周会、双周报、进度汇报 |

## 文件结构

```text
sjtu-ppt-kit/
├── README.md
├── SKILL.md
├── agents/openai.yaml
├── templates/
├── references/
├── scripts/
└── assets/SJTUBeamer/
```

## 参考资料

- [Beamer 主题选项](references/beamer-theme-options.md)
- [.tex 编写指南](references/tex-generation-guide.md)
- [模板示例](references/template-gallery.md)
- [编译指南](references/compilation-guide.md)
- [PDF→PPTX 转换](references/pdf-to-pptx-conversion.md)
- [讲稿备注指南](references/speaker-notes-guide.md)
