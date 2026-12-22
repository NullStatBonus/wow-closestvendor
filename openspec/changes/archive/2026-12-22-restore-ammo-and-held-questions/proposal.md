## Why

Ammo warnings, refills and the ammo row worked only on the Default profile. Existing characters moved to a personal profile, so they lost them without a message. A route question refused because another question was open was marked as asked. It never came back and it blocked lower warnings.

## What Changes

- Watch, show and buy ammo on every profile. Ammo controls need only a carried or equipped bow, crossbow or gun.
- Hold a warning while another question is open. Ask it after that question closes.
- Release a warning whose question cannot be shown, so that lower warnings are not blocked.
- Ask about reagents after the ammo question is answered at the same merchant.
- Treat hiding the interface as no answer, and ask the warning again afterwards.
- Open the `/cvn find` item list at the pointer, with its title.

## Impact

Affects the ammo reads in Core, the ammo controls in Options and the warning checks in Controller. Saved settings stay the same.
