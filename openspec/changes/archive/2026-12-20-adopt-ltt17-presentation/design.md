## Context

Existing integration mixes a shared controller with patches to its children and local fallback windows. Merchant and route actions can outlive the initiating context.

## Goals / Non-Goals

Use public controllers. Preserve routes and configuration. Keep queue policy (#115), saved data and waypoint decisions outside the library.

## Decisions

Embed minor 17 with LibStub, CallbackHandler and AceConfigRegistry. Require capabilities at use time. Use the named empty Escape root for movement, public tracker anchors for rows and native LTT controls. Keep one settings shell. Allow one question owner and verify the merchant and offer again at acceptance. A failed presentation can be retried by the player and cannot execute an action.

## Risks / Trade-offs

Competing prompts may leave a purchase unasked. Report the conflict and require a new explicit request. Simulations cannot prove native focus and combat. Repeat the approved flows on both clients before publishing.

## Migration Plan

Test a standalone package plus mixed loads. Restore the previous package and reload for rollback. Preserve character data.
