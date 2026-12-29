# Leave a Light On

*HackerQuest · Night Line · New operator opening in Godot*

[Platform 4B](arrival.png) · [Power log](log.png) · [Breaker tripped](tripped.png) · [Return signal](blink.png)

**You hack an abandoned subway station to get the lights on at home. Someone on a missing train asks you to blink them.**

## Platform 4B

Choose **New game**, create an operator, then choose **Go home**. If you have an existing game, use **New game / Switch operator** and an empty slot. **Continue** resumes that operator’s story. Begin underground with the character you just made. Your bedroll sits on a stack of pallets, one corner tucked up out of the drip. Across the platform, a faded orange octopus stretches over the desk.

**02:16.** The radio gets as far as “more rain” before your last battery dies. The lamp goes out. You shift your bedroll one tile to the left.

**02:17.** Right on time, the empty drinks machine lights up. Eight seconds of pink across the wet tiles. Then dark again.

> You’ve slept on Platform 4B long enough to know which tiles stay dry. Tonight you need to know where that machine gets its power.

One of the four lights on the repairs bench blinked in time with the machine. The standby screen caught the pulse. **Read the power log** is the first interaction. Tap a clear tile to walk, tap the bench to go there, or use the objective button.

You want the lamp over your bed back, and the radio you keep on for company. Pix hasn’t spoken yet.

## The first hack

**Power the platform lamp and the radio.** The night supply can run two devices. The switches have lost their labels, but the last technician’s test log is still there.

```text
    >_ service.log        LAST TESTS

    Vending               0  1  0  0
    Vending + radio       0  1  1  0
    Clock                 0  0  0  1
    Clock + platform      1  0  0  1

    night.pwr            [0][1][0][0]
    Load 1 / 2            CAPTURED
```

Each `1` runs one device. Tap the digits to edit the captured signal. The trace changes under your thumb. **Write signal** holds that pattern on the night supply. The room above the console shows exactly what you powered. The eight seconds are already recorded, so take your time.

<details>
<summary>How the player can work it out</summary>

Compare the vending tests. Only the third digit changed when the radio came on. Compare the clock tests. Only the first digit changed when the lamp came on. Keep those two, turn off the machine, and write **1010**.

The first hint points to a pair of rows. The second highlights what changed. The last explains the answer. The player still writes it. Retries always keep the same wiring.

</details>

| Write | Result |
| --- | --- |
| The original signal | The machine lights up again. You’re still sitting in the dark. |
| Vending + radio | The radio hisses. Pink light spills across the floor. The platform lamp stays dark. The display names both devices so you can change the right switch. |
| All zeroes | Everything goes dark except the standby screen. |
| Three or four switches | The meter warns you. Write anyway and the breaker trips. The room blacks out. **Reset breaker** keeps your edit for the next try. |
| Platform + radio | Warm light reaches your bed. The radio wakes up. The power holds. |

A failed attempt changes the room and teaches you something. Retries cost no money, Heat or energy.

## The return signal

Hold the camera on the wet tiles. Eight seconds pass. Then nine.

The radio identifies the source of the pulse. A train has been asking to stop at 4B. Every night, the only thing answering it was an empty drinks machine.

The station closed after the flood. Its standby panel still gives eight seconds of power to the last selected device whenever a train requests the stop. On the old line, a steady platform lamp meant someone was on duty. You’ve just told the train that, for the first time in twelve years, somebody is.

```text
    02:17   TRAIN 09 / REQUEST STOP
    4B    / OPERATOR ON DUTY
```

> **Pix**\
> Hey, it’s Pix. Train Nine is calling for help. It went under the bay twelve years ago.

**Listen to Train 09.** Another voice comes through, very close.

> **Unknown passenger**\
> I can see the orange octopus. Blink the platform light once so I know somebody’s there.

Use the **same four digits**. Choose one live bit and press **Send blink**. It drops for one beat and comes back automatically.

* **Blink the radio.** A click. Half a word. When the radio comes back, you hear “Hello? I’m still here.” Both devices are on again. Try the other bit.
* **Blink the lamp.** The octopus disappears into the dark for one beat. The radio stays on. Somebody answers.

> **Unknown passenger**\
> I saw it. Leave it on, will you? My sister’s meeting me under that octopus.

**Let Pix hear the reply.** Give the player time to read the passenger’s words before Pix recognizes the voice.

> **Pix**\
> That’s my sister on the train. She still thinks it’s the night of the flood.

Only now show **Lio · Train 09**. A ticket printer rattles over Pix’s open mic. The desk displays **Plaza · Ticket waiting**. Take the stairs when you’re ready. Mara’s first ticket and the permanent choice to keep her voice or take the fare still belong at the Plaza.

**Leave the lamp on when you go.** Every time you come home, the light falls on the spot where Lio expected her sister to be waiting.

## How the opening fits the station

* The repairs bench is the existing `repairs` waypoint. The first call uses the standby panel without requiring a laptop. Returning home leaves the bench free for restoration.
* This supply covers one lamp and one radio. Clearing the platform, drainage, full power for the workshop and opening the night garden remain separate projects.
* Pix’s first call and recognition use the original recordings with captions and playback controls. The new passenger lines are captioned. Lio’s window-seat recording still belongs to the sixth stop.
* The first wire trace now belongs to Mara at the Plaza. All six passenger choices, payouts and the Script Deck follow the original rules.

## Checkpoints

The operator starts with a `home:standby` entry in the existing per-operator signal drafts. Each write, reset and story step saves the new state before it appears. Pausing the app or using **Menu → Save and return to title** saves uncommitted switch edits as well. If a save fails, the same action stays available. Taking the stairs clears the draft and saves the Plaza as the destination. An absent entry leaves existing operators alone, including anyone with zero tickets.

[Opening and movement](../../../scripts/nightline/first_power.gd) · [Signal rules](../../../scripts/nightline/power_signal.gd) · [Story and feedback](../../../scripts/nightline/power_screen.gd) · [Console](../../../scripts/nightline/power_console.gd)

Run `tools/check_night_line.sh` for the isolated regression checks. The rules test covers all 16 words. Operator slots exercise failed writes, paused edits and later checkpoints. The navigation, portrait and readability checks cover the player-facing route.
