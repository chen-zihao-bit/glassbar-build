# Claude skills

Skills in this folder are auto-discovered by Claude Code (and compatible agents)
when working in this repo. They give the assistant domain guidance to draw on
while planning, building, and reviewing.

## `ui-ux-pro-max`

UI/UX design intelligence for web and mobile (explicitly covers Flutter): a
priority-ordered rule system covering accessibility, touch & interaction,
performance, style selection, layout/responsive, typography & color, animation,
forms & feedback, navigation patterns, and charts — plus a pre-delivery
checklist for app UI.

**Use it when** a task changes how a feature *looks, feels, moves, or is
interacted with* — designing screens, building/refactoring components, choosing
colors/type/spacing, or reviewing UI for UX/accessibility/visual consistency.

### Attribution & license

- **Source:** [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) · <https://uupm.cc>
- **Author:** NextLevelBuilder · **License:** MIT (Copyright (c) 2024 Next Level Builder)
- The MIT license permits use/modification/redistribution provided the copyright
  and permission notice are retained. This README preserves that notice.

### What's included vs. upstream

This template vendors only `ui-ux-pro-max/SKILL.md` — the framework-agnostic
methodology and rule reference that applies directly to Flutter app UI. The
upstream repo additionally ships web-oriented skills (`ui-styling` with
shadcn/Tailwind references and bundled fonts, `design`, `brand`, `slides`,
`banner-design`) and a Python `search.py` design-system generator with CSV data.
Those were intentionally left out to keep the template lightweight and mobile-
focused. To pull the full bundle (e.g. the `--design-system` generator), clone
the upstream repo or run its installer:

```bash
npx uipro-cli init --ai claude
```

> Note: the `search.py` CLI referenced inside `SKILL.md` is part of that full
> bundle and is not vendored here; the SKILL.md rule reference stands on its own.
