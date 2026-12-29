# Platform 4B

[Open the illustrated field guide and play the records](index.html) · [Compare seven views and rendering costs](compare.html) · [See the artwork and recording notes](sources.md)

## Finding home

In the Plaza, look for a pair of white globe lamps across from the red train, beside Nia’s radio shop. Walk to the stair rail and choose **Down to Platform 4B**. The staircase works in both directions. The first time you wake up underground, [bring back the lights](../first-power/README.md) at the orange bench.

The Market lies through the striped alley. Follow the service tunnel to the Underpass or take the footbridge from the Market to Corp Row. The datacenter has a sliding security door. The club leads to the flood tunnel into the Drowned Quarter. Walk up to a route and use its action when you want to cross. The map and objective button still offer quick travel. District locks and crew challenges apply either way.

Tap someone walking past to catch their attention. They’ll stop for you. Choose **Greet** or **Talk** to hear what’s going on in their neighborhood. You can also tap the big bowl above a noodle cart to walk to its counter. Check the price on the action button before you buy.

## Restoring the stop

Use the orange **Repairs** bench to clear the rubbish and switch on the work lights for free. The first paid project includes that cleanup if you skip it. The bench shows the actual bill, the next benefits and two optional parts. Choose **Visit** to find a supplier. **Send home** delivers the part immediately. You can also pick up parts in advance while exploring.

| Project | REP | Cash | With one part | With both | Total benefits from the station |
| --- | ---: | ---: | ---: | ---: | --- |
| Dry platform | 8 | $900 | $550 | $200 | +2 energy cap, 2 extra Heat lost overnight |
| Signal workshop | 15 | $3,000 | $2,100 | $1,200 | +3 energy cap, 4 extra Heat lost overnight, $10 per active shift |
| Night garden | 60 | $9,000 | $6,300 | $3,600 | +5 energy cap, 6 extra Heat lost overnight, $45 per active shift |

* **Dry platform** — Nia in the Plaza has a bilge pump. Bao at the Market has tile sealant. Each saves $350.
* **Signal workshop** — Bram in the Underpass has a circuit breaker. Fin on Corp Row has a copper coil. Each saves $900.
* **Night garden** — Tempo at the Darknet Cafe has grow lamps. Sula in the Drowned Quarter has a seed jar. Each saves $2,700. The Quarter opens at 85 REP, so you can plant earlier by paying for the missing part.

The teal **Furnish** cabinet offers ten fittings. A sleeper bunk raises your energy cap, a signal scrambler helps you shed Heat, and a neon nameplate puts your operator’s handle on the wall. Every 30 Style earns 1 REP per active shift. Restore the Darknet arcade project to play **One Credit** on your own cabinet.

The red jukebox starts working when you drain the platform. Walk up to it and choose **Play** to change the record. Once the leaks are sealed, the electrical hum of the station replaces the sound of dripping water. Restore the signal workshop to bring the drinks machine by the stairs back online. Peach soda restores one energy for $5.

## Hearing the street set

Open **Map → Local map → Places** in the Plaza or Darknet Cafe. Choose **Live set** and walk to the guitarist. Ask for **Live Wire** to change the music for your walk. The guitarist and speaker bars follow the beat. **Stop live set** brings back the old district track. You can also hear the song on your jukebox at home.

## Saves and verification

Existing operators keep their current tier, purchases, cash and energy cap. The game reads the original four housing IDs in order. Sweeping and delivered parts are saved per operator. A failed save cancels the transaction. Repairs rebuild the stop around the player.

The project’s [isolated check runner](../../../tools/check_night_line.sh) includes the following routes in both headless and rendered checks. Use `--preview` for screenshots on a graphical host.

* [Entrances and the home](../../../tests/undercity_test.gd) covers the street approaches, passages, changes of floor, furniture and jukebox.
* [Station repairs](../../../tests/platform_repairs_test.gd) visits each supplier, exercises prices, benefits and save behavior, and captures several screen sizes.
* [Street life](../../../tests/street_life_test.gd) covers commuters, services, street props and audio.
* [Compatibility](../../../tests/save_compatibility.gd) checks older operator saves. [Navigation](../../../tests/navigation_test.gd) checks focus, activation and cancellation.

Gallery images come directly from the game with staged test operators. Different shots can show different balances, equipment or objectives.
