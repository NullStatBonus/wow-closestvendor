## Context

The header and Profiles route both depended on an initialized profile store. A nonempty realm is unavailable on regional-name clients.

## Goals / Non-Goals

Preserve the existing character keys and LTT presentation. Do not infer assignments from partial identity or change storage ownership.

## Decisions

Prefer the existing name and realm when the realm is present. On regional clients use the unmodified name, surname and game ruleset. Keep the reserved separator for personal profiles. Report a distinct error for an unreadable identity or profile store using LTT's existing disabled state.

LTT status messages require two text parts. Use a shared form heading with a separate description visible only during previews. Preserve row width while scaling the cog hit area. Its icon follows text opacity independently of the panel.

## Risks / Trade-offs

A missing game rule or partial name blocks profile writes. The character retains ordinary settings. An assigned or malformed profile must never be overwritten as a new profile.

The playtest also exposed an unsaved sound switch and a toast shown for Warning. Use one saved cue and channel, visual-only samples and the same toast item as live notifications. The reagent list supplies both warning and shopping rules, so either feature enables it.
