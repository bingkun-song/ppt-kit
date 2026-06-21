---
name: sjtu-ppt-kit
description: Create Shanghai Jiao Tong University style Beamer presentations from project notes, figures, and experiment results. Use when Codex needs to build or update weekly group meeting slides, academic reports, thesis defenses, LaTeX Beamer decks, or convert compiled PDF slides to PPTX. Also use when a user has an existing project folder with results or figures and wants Codex to scaffold a separate PPT workspace and compile it.
---

# SJTU PPT Kit

Use the bundled templates, scripts, and references to create self-contained SJTU-style Beamer slide projects.

## Core Workflow

1. Choose a template from `templates/`:
   - `group-meeting.tex` for weekly progress reports
   - `academic-report.tex` for course or research presentations
   - `thesis-defense.tex` for defense decks
2. For a new external PPT workspace, run `scripts/new_ppt_project.ps1`.
3. Put experiment outputs in `results/` and diagrams in `figures/`.
4. Write or update the `.tex` file using concise, conclusion-first slide titles.
5. Compile with `scripts/compile_tex.ps1`.
6. If requested, convert the compiled PDF with `scripts/pdf_to_pptx.py`.

## Using External Project Results

When the user already has a project folder with generated figures:

1. Create a separate `ppt/` directory near that project with `scripts/new_ppt_project.ps1`.
2. Copy only the figures needed for the current talk into `ppt/results/` or `ppt/figures/`.
3. Keep one core message per slide.
4. Prefer one strong result figure per slide over dense multi-figure layouts.

## References

Read only the references needed for the task:

- `references/template-gallery.md` to choose a template or presentation style
- `references/beamer-theme-options.md` to change theme combinations
- `references/tex-generation-guide.md` before drafting or heavily revising slide content
- `references/compilation-guide.md` when compiling or diagnosing LaTeX issues
- `references/pdf-to-pptx-conversion.md` when exporting to PPTX
- `references/speaker-notes-guide.md` when the user wants speaker notes

## Important Constraints

- Avoid `\institute` unless the user explicitly wants it.
- Replace or remove `\makebottom`; prefer repeating `\maketitle` for the final slide.
- Keep only page numbers in navigation with `\setbeamertemplate{navigation symbols}{\insertframenumber/\inserttotalframenumber}`.
- Treat overflow warnings from `scripts/compile_tex.ps1` as real layout issues to fix.
- Prefer splitting crowded slides over shrinking text aggressively.
