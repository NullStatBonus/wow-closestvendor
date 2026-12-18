# Design

## Context

The merchant API can return incomplete data or reject a submitted request later. The native waypoint slot is shared with the player.

## Goals / Non-Goals

Prevent guessed purchases and stale waypoint ownership. Preserve purchase defaults and saved data.

## Decisions

Validate both merchant formats at the adapter boundary. Recheck delayed orders against current offers. Report requests at quoted prices because a bag delta can include manual purchases. Reuse bounded item retries. Treat unreadable waypoints as unknown. Use explicit bag state on CheckThat 1.5.0 for both clients.

## Risks / Trade-offs

Incomplete data can delay or skip a refill. The game can still decline a request. Verify the live core plan on both clients before publishing.
