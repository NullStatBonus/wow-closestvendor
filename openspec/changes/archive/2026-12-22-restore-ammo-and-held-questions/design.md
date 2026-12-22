## Decisions

- Read ammo from the Adapter directly. The profile kind no longer matters to live reads or controls.
- Treat another open question as a hold, like combat, so that nothing is marked as handled. Asking and retrying would repeat a chat line at every check.
- Use the existing five-second re-check while a warning is held. No new event or callback is needed.
- Tell a hidden interface from Cancel by checking whether UIParent is shown when the question closes. The library reports both the same way.
- Run the waiting purchase half a second after the answer, so that bags and money are current.
- Automatic mode asks nothing, so another question does not hold it.
